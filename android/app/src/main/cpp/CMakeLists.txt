cmake_minimum_required(VERSION 3.22.1)
project(shonenx_discord_rpc LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(discord_partner_sdk REQUIRED CONFIG)

add_library(shonenx_discord_rpc SHARED
    discord_rpc_jni.cpp
)

target_link_libraries(shonenx_discord_rpc
    discord_partner_sdk::discord_partner_sdk
    log
)
