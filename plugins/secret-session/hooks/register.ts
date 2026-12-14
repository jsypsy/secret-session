import type { Register } from 'claude-code'

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await $.command.register({
      name: 'secret-setup',
      description: 'PowerShell 에 claude-secret 명령 설치 (다시 실행하면 최신 버전으로 갱신)',
    })
    return next(e)
  })

  on('command.run', { command: 'secret-setup' }, async ($, e) => {
    const argv = [
      'powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass',
      '-File', `${$.plugin.root}/scripts/setup.ps1`,
    ]
    const { exitCode, stdout, stderr } = await $.process.run(argv)
    return { text: exitCode === 0 ? stdout : `claude-secret 설치 실패:\n${stderr}` }
  })
}
