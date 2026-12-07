export async function register() {
  const { serverEnvironment } = await import('./lib/environment/server');
  serverEnvironment();
}
