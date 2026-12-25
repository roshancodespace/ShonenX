/// Android Discord RPC connection method.
///
/// Desktop always uses local IPC (plus optional Gateway sign-in).
enum DiscordRpcMode {
  socialSdk,
  gateway,
}
