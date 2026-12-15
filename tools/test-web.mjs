import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const windows = process.platform === 'win32';
const localSdk = join(root, '.flutter-sdk');
const sdk = process.env.FLUTTER_ROOT ?? (existsSync(localSdk) ? localSdk : null);
const flutter = sdk ? join(sdk, 'bin', windows ? 'flutter.bat' : 'flutter') : 'flutter';
function run(command, args, cwd) {
  const shell = windows && (command === 'flutter' || /\.(bat|cmd)$/i.test(command));
  const executable = shell && command.includes(' ') ? `"${command}"` : command;
  const result = spawnSync(executable, args, { cwd, stdio: 'inherit', shell });
  if (result.error || result.status !== 0) process.exit(result.status || 1);
}
run(process.execPath, ['--test', 'tools/storage-migration.test.mjs'], root);
run(flutter, ['pub', 'get', '--enforce-lockfile'], join(root, 'flutter_app'));
run(
  flutter,
  ['test', '--no-pub', '--reporter', 'expanded', '--concurrency=2'],
  join(root, 'flutter_app'),
);
