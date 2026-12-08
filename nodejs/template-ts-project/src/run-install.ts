import fs from 'node:fs';
import path from 'node:path';
import { parseArgs } from 'node:util';

import { ConfigError, DEFAULTS_FILE, loadConfig } from './config.ts';
import type { BuildOptions, Config } from './config.ts';
import { renderGrubCfg } from './lib/grub-menu.ts';
import {
  InstallError, cleanupAll, cleanupOnSignals, info, step,
} from './lib/run.ts';
import { checkPc } from './steps/1-check-pc.ts';
import { checkTarget } from './steps/2-check-target.ts';
import { getDebian } from './steps/3-get-debian.ts';
import { setUpVivienneOS } from './steps/4-set-up.ts';
import { compressSystem } from './steps/5-compress.ts';
import { writeStick } from './steps/6-write-stick.ts';


// ========================================================================= //
//                                   USAGE                                   //
// ========================================================================= //

const USAGE = `VivienneOS installer

Write a stick:        sudo "$(command -v node)" src/run-install.ts /dev/sdX
Build an image file:  sudo "$(command -v node)" src/run-install.ts --image FILE
Start a config file:  node src/run-install.ts --print-config > my.json
Check a config file:  node src/run-install.ts --config my.json --check-config

Options:
  --config FILE       settings to change from vivienneos.json
  --iso FILE          use a Debian Live GNOME ISO you already have
  --image FILE        build an image file instead of writing a stick
  --workdir DIR       where to build (needs about 25 GB; default ./work)
  --allow-any-disk    allow a target disk that isn't USB or SD
  --print-config      print the default settings and stop
  --check-config      check the settings, print the boot menu and stop
  -h, --help          show this help
`;


// ========================================================================= //
//                                   MAIN                                    //
// ========================================================================= //

async function main(): Promise<number> {
  let args;
  try {
    args = parseArgs({
      allowPositionals: true,
      options: {
        'config': { type: 'string' },
        'iso': { type: 'string' },
        'image': { type: 'string' },
        'workdir': { type: 'string', default: 'work' },
        'allow-any-disk': { type: 'boolean', default: false },
        'print-config': { type: 'boolean', default: false },
        'check-config': { type: 'boolean', default: false },
        'help': { type: 'boolean', short: 'h', default: false },
      },
    });
  } catch (e) {
    console.error(`${(e as Error).message}\n\n${USAGE}`);
    return 2;
  }
  const { values: opt, positionals } = args;

  if (opt.help) {
    process.stdout.write(USAGE);
    return 0;
  }
  if (opt['print-config']) {
    process.stdout.write(fs.readFileSync(DEFAULTS_FILE, 'utf8'));
    return 0;
  }

  let config: Config;
  try {
    config = loadConfig(opt.config);
  } catch (e) {
    if (e instanceof ConfigError) {
      console.error(e.message);
      return 1;
    }
    throw e;
  }

  if (opt['check-config']) {
    printSummary(config);
    return 0;
  }

  // ** Building ** //
  // Exactly one target: a device or --image.
  const device = positionals[0];
  if (positionals.length > 1 || (device === undefined) === !opt.image) {
    console.error(`Give either a device (/dev/sdX) or --image FILE.\n\n` +
      USAGE);
    return 2;
  }
  cleanupOnSignals();
  try {
    await build(config, {
      device,
      image: opt.image,
      iso: opt.iso,
      workdir: path.resolve(opt.workdir),
      allowAnyDisk: opt['allow-any-disk'],
    });
    return 0;
  } catch (e) {
    // Expected problems read as plain messages; anything else also says
    // it's unexpected, still without a stack trace.
    const msg = e instanceof Error ? e.message : String(e);
    console.error(e instanceof InstallError ? `\n${msg}`
      : `\nUnexpected error: ${msg}`);
    return 1;
  } finally {
    await cleanupAll();
  }
}


// ========================================================================= //
//                                   BUILD                                   //
// ========================================================================= //

/**
 * The six steps, in order: one file each in steps/.
 */
async function build(c: Config, o: BuildOptions): Promise<void> {
  const started = Date.now();
  const n = 6;

  step(1, n, 'Checking this PC');
  await checkPc(o.workdir);

  step(2, n, o.device ? `Checking ${o.device}` : `Checking ${o.image}`);
  const disk = await checkTarget(c, o);

  step(3, n, 'Getting Debian 13 Live GNOME');
  const rootfs = await getDebian(c, o.workdir, o.iso);

  step(4, n, 'Setting up VivienneOS in the system image');
  const { chroot, files } = await setUpVivienneOS(c, rootfs, o.workdir);

  step(5, n, 'Compressing the new system image');
  const squashfs = await compressSystem(rootfs, o.workdir);

  step(6, n, `Writing ${disk ? disk.path : o.image}`);
  await writeStick(c, disk ?? o.image!, chroot, { ...files, squashfs },
    o.workdir);

  const min = Math.round((Date.now() - started) / 60000);
  console.log(`\nDone in ${min} minutes.`);
  info(disk ? `${disk.path} is ready. Eject it, then boot from it.`
    : `${o.image} is ready. Write it to a stick with dd, or boot it in ` +
      'a virtual machine.');
  info(`${o.workdir} now only holds Debian's ISO. Keep it to skip the ` +
    'download next time, or delete it.');
}


// ========================================================================= //
//                                  SUMMARY                                  //
// ========================================================================= //

function printSummary(c: Config): void {
  const line = (k: string, v: string) => console.log(`${k.padEnd(14)} ${v}`);
  console.log('Settings OK.\n');
  line('Computer name', c.system.hostname ?? '(Debian\'s default)');
  line('Time zone', `${c.system.timezone}, hardware clock ` +
    c.system.hardware_clock);
  for (const a of c.accounts) {
    const extra = [a.sudo ? 'sudo' : 'no sudo',
      a.password_hash ? 'password hash' : 'password set',
      ...(a.force_password_change ? ['new password at first login'] : [])];
    line(`Account`, `${a.name} ("${a.full_name}"): ${extra.join(', ')}`);
  }
  line('Packages', `+${c.packages.install.length} ` +
    `-${c.packages.remove.length}`);
  line('Flatpak apps', c.flatpak.apps.join(', ') || 'none');
  line('Firewall', c.firewall.enabled
    ? `${c.firewall.incoming} in, ${c.firewall.outgoing} out, ` +
      `${c.firewall.allow_in.length} rule(s)` : 'off');
  if (c.overlay_dir !== null) {
    line('Overlay', c.overlay_dir);
  }
  if (c.post_install_script !== null) {
    line('Your script', c.post_install_script);
  }
  line('Partitions', `EFI ${c.partitions.efi_size}, LIVE ` +
    `${c.partitions.live_size}, persistence ` +
    `${c.partitions.persistence_size ?? 'rest of the stick'}`);
  console.log('\nBoot menu (grub.cfg):\n');
  process.stdout.write(renderGrubCfg(c, '<LIVE-UUID>'));
}

process.exitCode = await main();
