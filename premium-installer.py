#!/usr/bin/env python3
import argparse, datetime, json, os, re, shutil, subprocess, sys, importlib
system=importlib.import_module("premium-system")
from pathlib import Path
ROOT=Path(__file__).resolve().parent
HOME=Path.home()
DATA=Path(os.environ.get('XDG_DATA_HOME', HOME/'.local/share'))
CONF=Path(os.environ.get('XDG_CONFIG_HOME', HOME/'.config'))
STATE=Path(os.environ.get('XDG_STATE_HOME', HOME/'.local/state'))/'cachyos-premium'
ID='org.cachyos.premium.desktop'
SOURCE=ROOT/'look-and-feel/CachyOS Premium'
WIDGETS=['clock','controlcenter','dock','launcher','notifications']
PAIRS=[('color-schemes/CachyOSPremium.colors',DATA/'color-schemes/CachyOSPremium.colors'),('plasma-style/CachyOSPremium',DATA/'plasma/desktoptheme/CachyOSPremium'),('icons/CachyOSPremium',DATA/'icons/CachyOSPremium'),('cursors/CachyOSPremium-Cursors',DATA/'icons/CachyOSPremium-Cursors'),('wallpapers/CachyOSPremium',DATA/'wallpapers/CachyOSPremium'),('window-decorations/CachyOSPremium',DATA/'aurorae/themes/CachyOSPremium'),('kvantum/CachyOSPremium',CONF/'Kvantum/CachyOSPremium')]+[(f'plasmoids/org.cachyos.premium.{w}',DATA/f'plasma/plasmoids/org.cachyos.premium.{w}') for w in WIDGETS]
CONFIGS=['kdeglobals','kcminputrc','kwinrc','plasmarc','plasmashellrc','plasma-org.kde.plasma.desktop-appletsrc','Kvantum/kvantum.kvconfig','kdedefaults']
def run(*args): subprocess.run(args,check=True)
def exists(p): return p.exists() or p.is_symlink()
def remove(p):
    if p.is_symlink() or p.is_file(): p.unlink()
    elif p.is_dir(): shutil.rmtree(p)
def clone(src,dst):
    dst.parent.mkdir(parents=True,exist_ok=True)
    if src.is_symlink(): dst.symlink_to(os.readlink(src))
    elif src.is_dir(): shutil.copytree(src,dst,symlinks=True)
    else: shutil.copy2(src,dst)
def layout_text():
    raw=(SOURCE/'contents/layouts/org.kde.plasma.desktop-layout.js').read_text()
    if 'plasma.loadSerializedLayout(layout);' not in raw or 'var template =' not in raw:
        raise ValueError('Disposition portable invalide')
    return raw
def preflight():
    missing=[s for s,_ in PAIRS if not (ROOT/s).exists()]
    for p in ['metadata.json','contents/defaults','contents/layouts/org.kde.plasma.desktop-layout.js']:
        if not (SOURCE/p).is_file(): missing.append(str(SOURCE/p))
    if missing: raise RuntimeError('Fichiers manquants : '+', '.join(missing))
    layout_text()
    for cmd in ['plasma-apply-lookandfeel','kwriteconfig6']:
        if not shutil.which(cmd): raise RuntimeError('Commande manquante : '+cmd)
    print('Sources et commandes principales présentes.')
    if not shutil.which('kvantummanager'): print('ATTENTION : Kvantum non détecté. Installer le paquet kvantum avant activation.')
    if shutil.which('pacman'):
        subprocess.run(['pacman','-Q','plasma-workspace','plasma-desktop','kvantum'],check=False)
    print('Options système disponibles : --rounded-corners, --plymouth, --login-manager.')
    for name in ['kwin-effect-rounded-corners-git','plymouth','mkinitcpio','plasma-login-manager']:
        if shutil.which('pacman'):
            r=subprocess.run(['pacman','-Q',name],capture_output=True,text=True); print(r.stdout.strip() if r.returncode==0 else name+' : non détecté (optionnel)')
def snapshot(targets):
    STATE.mkdir(parents=True,exist_ok=True)
    b=STATE/datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f'); b.mkdir(mode=0o700)
    records=[]
    for i,p in enumerate(dict.fromkeys(targets)):
        present=exists(p); records.append({'path':str(p),'present':present,'slot':str(i)})
        if present: clone(p,b/str(i))
    (b/'manifest.json').write_text(json.dumps(records,indent=2)); print('Sauvegarde :',b,flush=True); return b
def install(args):
    preflight()
    if args.check: return
    if args.apply and not shutil.which('kvantummanager'): raise RuntimeError('Installer Kvantum avant --apply')
    if args.layout and not args.apply: raise RuntimeError('--layout exige --apply')
    if args.apply and not os.environ.get('DBUS_SESSION_BUS_ADDRESS'): raise RuntimeError('Lancer depuis une session Plasma ouverte')
    if args.layout and input('Remplacer les panneaux et la disposition actuels ? Taper OUI : ')!='OUI': raise RuntimeError('Annulé')
    dest=DATA/'plasma/look-and-feel'/ID; legacy=HOME/'.icons/CachyOSPremium-Cursors'
    targets=[p for _,p in PAIRS]+[dest,legacy]+[CONF/c for c in CONFIGS]
    b=snapshot(targets)
    try:
        for src,p in PAIRS:
            # Never merge old assets: avoid stale SVGZ files and obsolete QML.
            remove(p); clone(ROOT/src,p)
        remove(dest); clone(SOURCE,dest)
        m=dest/'metadata.json'; meta=json.loads(m.read_text()); meta['KPlugin']['Id']=ID; m.write_text(json.dumps(meta,indent=4,ensure_ascii=False)+'\n')
        (dest/'contents/layouts/org.kde.plasma.desktop-layout.js').write_text(layout_text())
        remove(legacy); legacy.parent.mkdir(parents=True,exist_ok=True); legacy.symlink_to(DATA/'icons/CachyOSPremium-Cursors')
        if args.apply:
            run('kwriteconfig6','--file',str(CONF/'Kvantum/kvantum.kvconfig'),'--group','General','--key','theme','CachyOSPremium')
            cmd=['plasma-apply-lookandfeel','--apply',ID]
            if args.layout: cmd.append('--resetLayout')
            run(*cmd)
        print('Terminé. Reconnexion recommandée. Sauvegarde :',b)
    except BaseException:
        print('Installation interrompue. Pour restaurer après fermeture de la session Plasma : ./install.sh --restore',b,file=sys.stderr); raise
def restore(path):
    b=Path(path).resolve()
    if b.parent!=STATE.resolve(): raise RuntimeError('Sauvegarde hors du répertoire prévu')
    if os.environ.get('XDG_CURRENT_DESKTOP','').lower().find('kde')>=0 or subprocess.run(['pgrep','-u',str(os.getuid()),'-x','plasmashell'],stdout=subprocess.DEVNULL).returncode==0: raise RuntimeError('Fermer la session Plasma et lancer depuis un TTY avant restauration')
    records=json.loads((b/'manifest.json').read_text())
    allowed={str(p) for _,p in PAIRS}|{str(DATA/'plasma/look-and-feel'/ID),str(HOME/'.icons/CachyOSPremium-Cursors')}|{str(CONF/c) for c in CONFIGS}
    for r in records:
        if r['path'] not in allowed or not re.fullmatch(r'[0-9]+',r['slot']): raise RuntimeError('Destination ou slot de restauration invalide')
        if r['present'] and not exists(b/r['slot']): raise RuntimeError('Sauvegarde incomplète')
    for r in records:
        p=Path(r['path']); remove(p)
        if r['present']: clone(b/r['slot'],p)
    print('Restauration terminée. Reconnecte-toi.')
def main():
    p=argparse.ArgumentParser(description='CachyOS Premium V2 — options système explicites')
    for flag in ['check','apply','layout','rounded-corners','plymouth','login-manager','full']:
        p.add_argument('--'+flag,action='store_true')
    p.add_argument('--restore',metavar='DOSSIER'); p.add_argument('--restore-system',metavar='DOSSIER'); a=p.parse_args()
    if os.getuid()==0: p.error('Ne pas lancer avec sudo')
    options=a.apply or a.layout or a.rounded_corners or a.plymouth or a.login_manager or a.full
    if a.restore or a.restore_system:
        if options or a.check or (a.restore and a.restore_system): p.error('Une seule option de restauration, sans autres options')
        if a.restore: restore(a.restore)
        else: system.restore_system(a.restore_system)
        return
    if a.check:
        if options: p.error('--check doit être utilisé seul')
        preflight(); return
    if a.full: a.apply=a.rounded_corners=a.plymouth=a.login_manager=True
    if a.layout and not a.apply: p.error('--layout exige --apply')
    # Validate optional dependencies before making any change.
    if a.rounded_corners: system.supported()
    if a.plymouth: system.ply_check()
    if a.login_manager: system.login_check()
    if a.apply or not (a.rounded_corners or a.plymouth or a.login_manager): install(a)
    if a.rounded_corners: system.rounded(snapshot,CONF)
    if a.plymouth: system.plymouth()
    if a.login_manager: system.login()
if __name__=='__main__':
    try: main()
    except (RuntimeError,ValueError,OSError,subprocess.CalledProcessError) as e: sys.exit(str(e))
