#define DISCORDPP_IMPLEMENTATION
#include <discordpp.h>

#include <jni.h>
#include <android/log.h>
#include <atomic>
#include <memory>
#include <mutex>
#include <string>

#define LOG_TAG "ShonenXDiscordRPC"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)

namespace {
std::mutex g_mutex;
std::shared_ptr<discordpp::Client> g_client;
JavaVM* g_jvm = nullptr;
jobject g_activity = nullptr;

void notifyTokenReceived(const std::string& accessToken, int tokenType) {
    if (!g_jvm || !g_activity) return;
    JNIEnv* env = nullptr;
    bool attached = false;
    if (g_jvm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
        if (g_jvm->AttachCurrentThread(&env, nullptr) != JNI_OK) return;
        attached = true;
    }
    jclass cls = env->GetObjectClass(g_activity);
    jmethodID mid = env->GetMethodID(cls, "onDiscordTokenReceived", "(Ljava/lang/String;I)V");
    if (mid) {
        jstring jToken = env->NewStringUTF(accessToken.c_str());
        env->CallVoidMethod(g_activity, mid, jToken, static_cast<jint>(tokenType));
        env->DeleteLocalRef(jToken);
    }
    env->DeleteLocalRef(cls);
    if (attached) g_jvm->DetachCurrentThread();
}

void notifyConnected() {
    if (!g_jvm || !g_activity) return;
    JNIEnv* env = nullptr;
    bool attached = false;
    if (g_jvm->GetEnv(reinterpret_cast<void**>(&env), JNI_VERSION_1_6) != JNI_OK) {
        if (g_jvm->AttachCurrentThread(&env, nullptr) != JNI_OK) return;
        attached = true;
    }
    jclass cls = env->GetObjectClass(g_activity);
    jmethodID mid = env->GetMethodID(cls, "onDiscordReady", "()V");
    if (mid) {
        env->CallVoidMethod(g_activity, mid);
    }
    env->DeleteLocalRef(cls);
    if (attached) g_jvm->DetachCurrentThread();
}

void attachStatusCallback(const std::shared_ptr<discordpp::Client>& client) {
    client->SetStatusChangedCallback([](discordpp::Client::Status status,
                                        discordpp::Client::Error error,
                                        int32_t errorDetail) {
        LOGI("Discord client status=%d error=%d detail=%d",
             static_cast<int>(status), static_cast<int>(error), errorDetail);
        if (status == discordpp::Client::Status::Ready) {
            notifyConnected();
        }
    });
}

std::string jstringToStd(JNIEnv* env, jstring str) {
    if (!str) return "";
    const char* chars = env->GetStringUTFChars(str, nullptr);
    if (!chars) return "";
    std::string result(chars);
    env->ReleaseStringUTFChars(str, chars);
    return result;
}
} // namespace

extern "C" {

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordInit(
    JNIEnv* env, jobject thiz, jlong appId) {
    if (!g_jvm) env->GetJavaVM(&g_jvm);
    if (!g_activity) g_activity = env->NewGlobalRef(thiz);
    std::lock_guard<std::mutex> lock(g_mutex);
    if (!g_client) {
        g_client = std::make_shared<discordpp::Client>();
        g_client->SetApplicationId(static_cast<uint64_t>(appId));
        LOGI("Initialized Discord Social SDK client for appId=%llu",
             static_cast<unsigned long long>(appId));
    }
}

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordAuthorize(
    JNIEnv* env, jobject thiz, jlong appId) {
    if (!g_jvm) env->GetJavaVM(&g_jvm);
    if (!g_activity) g_activity = env->NewGlobalRef(thiz);
    std::shared_ptr<discordpp::Client> client;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (!g_client) {
            g_client = std::make_shared<discordpp::Client>();
            g_client->SetApplicationId(static_cast<uint64_t>(appId));
            attachStatusCallback(g_client);
        }
        client = g_client;
    }

    auto verifier = client->CreateAuthorizationCodeVerifier();
    discordpp::AuthorizationArgs args;
    args.SetClientId(static_cast<uint64_t>(appId));
    args.SetScopes(discordpp::Client::GetDefaultPresenceScopes());
    args.SetCodeChallenge(verifier.Challenge());

    client->Authorize(
        std::move(args),
        [client, appId, codeVerifier = verifier.Verifier()](
            discordpp::ClientResult result,
            std::string code,
            std::string redirectUri) {
            if (!result.Successful()) {
                LOGE("Authorize failed: %s", result.Error().c_str());
                return;
            }
            client->GetToken(
                static_cast<uint64_t>(appId),
                code,
                codeVerifier,
                redirectUri,
                [client](
                    discordpp::ClientResult tokenResult,
                    std::string accessToken,
                    std::string /*refreshToken*/,
                    discordpp::AuthorizationTokenType tokenType,
                    int32_t /*expiresIn*/,
                    std::string /*scopes*/) {
                    if (!tokenResult.Successful()) {
                        LOGE("GetToken failed: %s", tokenResult.Error().c_str());
                        return;
                    }
                    client->UpdateToken(
                        tokenType,
                        accessToken,
                        [client, accessToken, tokenType](discordpp::ClientResult updateResult) {
                            if (updateResult.Successful()) {
                                client->Connect();
                                notifyTokenReceived(accessToken, static_cast<int>(tokenType));
                                LOGI("Discord Social SDK OAuth2 connected");
                            } else {
                                LOGE("UpdateToken failed: %s", updateResult.Error().c_str());
                            }
                        });
                });
        });
}

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordConnectWithToken(
    JNIEnv* env, jobject thiz, jlong appId, jstring jAccessToken, jint tokenType) {
    if (!g_jvm) env->GetJavaVM(&g_jvm);
    if (!g_activity) g_activity = env->NewGlobalRef(thiz);
    std::shared_ptr<discordpp::Client> client;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (!g_client) {
            g_client = std::make_shared<discordpp::Client>();
            g_client->SetApplicationId(static_cast<uint64_t>(appId));
            attachStatusCallback(g_client);
        }
        client = g_client;
    }
    auto accessToken = jstringToStd(env, jAccessToken);
    if (accessToken.empty()) return;
    client->UpdateToken(
        static_cast<discordpp::AuthorizationTokenType>(tokenType),
        accessToken,
        [client, accessToken, tokenType](discordpp::ClientResult updateResult) {
            if (updateResult.Successful()) {
                client->Connect();
                notifyTokenReceived(accessToken, tokenType);
                LOGI("Discord Social SDK reconnected from saved token");
            } else {
                LOGE("Reconnect UpdateToken failed: %s", updateResult.Error().c_str());
            }
        });
}

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordRunCallbacks(
    JNIEnv* /*env*/, jobject /*thiz*/) {
    discordpp::RunCallbacks();
}

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordUpdatePresence(
    JNIEnv* env, jobject /*thiz*/,
    jstring jDetails, jstring jState,
    jstring jLargeImage, jstring jLargeText,
    jstring jSmallImage, jstring jSmallText,
    jlong startTimestampSec, jlong endTimestampSec,
    jint activityType) {
    std::shared_ptr<discordpp::Client> client;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        client = g_client;
    }
    if (!client) return;

    discordpp::Activity activity;
    activity.SetName("ShonenX");
    activity.SetType(static_cast<discordpp::ActivityTypes>(activityType));
    activity.SetSupportedPlatforms(
        static_cast<discordpp::ActivityGamePlatforms>(
            static_cast<uint32_t>(discordpp::ActivityGamePlatforms::Desktop) |
            static_cast<uint32_t>(discordpp::ActivityGamePlatforms::IOS) |
            static_cast<uint32_t>(discordpp::ActivityGamePlatforms::Android)));

    auto details = jstringToStd(env, jDetails);
    if (!details.empty()) activity.SetDetails(details);

    auto state = jstringToStd(env, jState);
    if (!state.empty()) activity.SetState(state);

    auto largeImage = jstringToStd(env, jLargeImage);
    auto largeText = jstringToStd(env, jLargeText);
    auto smallImage = jstringToStd(env, jSmallImage);
    auto smallText = jstringToStd(env, jSmallText);
    if (!largeImage.empty() || !largeText.empty() || !smallImage.empty() || !smallText.empty()) {
        discordpp::ActivityAssets assets;
        if (!largeImage.empty()) assets.SetLargeImage(largeImage);
        if (!largeText.empty()) assets.SetLargeText(largeText);
        if (!smallImage.empty()) assets.SetSmallImage(smallImage);
        if (!smallText.empty()) assets.SetSmallText(smallText);
        activity.SetAssets(assets);
    }

    if (startTimestampSec > 0 || endTimestampSec > 0) {
        discordpp::ActivityTimestamps timestamps;
        if (startTimestampSec > 0) timestamps.SetStart(static_cast<uint64_t>(startTimestampSec));
        if (endTimestampSec > 0) timestamps.SetEnd(static_cast<uint64_t>(endTimestampSec));
        activity.SetTimestamps(timestamps);
    }

    client->UpdateRichPresence(std::move(activity), [](discordpp::ClientResult result) {
        if (!result.Successful()) {
            LOGE("UpdateRichPresence failed: %s", result.Error().c_str());
        } else {
            LOGI("UpdateRichPresence succeeded");
        }
    });
}

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordClearPresence(
    JNIEnv* /*env*/, jobject /*thiz*/) {
    std::shared_ptr<discordpp::Client> client;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        client = g_client;
    }
    if (client) {
        client->ClearRichPresence();
    }
}

JNIEXPORT void JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordDisconnect(
    JNIEnv* /*env*/, jobject /*thiz*/) {
    std::lock_guard<std::mutex> lock(g_mutex);
    if (g_client) {
        g_client->Disconnect();
        g_client.reset();
    }
}

JNIEXPORT jobjectArray JNICALL
Java_com_roshancodespace_shonenx_MainActivity_nativeDiscordGetCurrentUser(
    JNIEnv* env, jobject /*thiz*/) {
    std::shared_ptr<discordpp::Client> client;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        client = g_client;
    }
    if (!client) return nullptr;

    auto userOpt = client->GetCurrentUserV2();
    if (!userOpt.has_value()) return nullptr;
    const auto& user = userOpt.value();

    jclass strClass = env->FindClass("java/lang/String");
    jobjectArray result = env->NewObjectArray(3, strClass, nullptr);
    env->SetObjectArrayElement(result, 0, env->NewStringUTF(user.Username().c_str()));
    env->SetObjectArrayElement(result, 1, env->NewStringUTF(user.DisplayName().c_str()));
    auto avatar = user.AvatarUrl(
        discordpp::UserHandle::AvatarType::Png,
        discordpp::UserHandle::AvatarType::Png);
    env->SetObjectArrayElement(result, 2, env->NewStringUTF(avatar.c_str()));
    return result;
}

} // extern "C"
