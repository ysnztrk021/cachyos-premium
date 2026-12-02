"""Optional system integrations; never run the whole installer as root."""
import datetime, os, re, shutil, subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parent
BASE=Path('/var/lib/cachyos-premium/backups')
EFFECT='kwin4_effect_shapecorners'
ROUND={'ActiveShadowUseCustom':'true','InactiveCornerRadius':'14','InactiveOutlineColor':'100,116,139','InactiveOutlineColor2':'100,116,139','InactiveOutlineGradientAngle':'35','InactiveSecondOutlineThickness':'0','InactiveShadowColor':'5,8,20','InactiveShadowUseCustom':'true','OutlineColor':'196,181,253','OutlineColor2':'196,181,253','OutlineGradientAngle':'60','SecondOutlineThickness':'0','ShadowColor':'5,8,20','Size':'14','UseNativeDecorationShadows':'false'}
PLY=('plymouth/cachyos-premium','/usr/share/plymouth/themes/cachyos-premium')
LOGIN=[('color-schemes/CachyOSPremium.colors','/usr/share/color-schemes/CachyOSPremium.colors'),('plasma-style/CachyOSPremium','/usr/share/plasma/desktoptheme/CachyOSPremium'),('icons/CachyOSPremium','/usr/share/icons/CachyOSPremium'),('cursors/CachyOSPremium-Cursors','/usr/share/icons/CachyOSPremium-Cursors'),('wallpapers/CachyOSPremium','/usr/share/wallpapers/CachyOSPremium')]
def run(*a): subprocess.run(a,check=True)
def output(*a): return subprocess.check_output(a,text=True).strip()
def sudo(*a): run('sudo',*map(str,a))
def require(*cmds):
    for c in cmds:
        if not shutil.which(c): raise RuntimeError('Commande manquante : '+c)
def supported():
    require('busctl','kwriteconfig6')
    result=output('busctl','--user','call','org.kde.KWin','/Effects','org.kde.kwin.Effects','isEffectSupported','s',EFFECT)
    if result!='b true': raise RuntimeError('Rounded Corners non pris en charge par KWin actif : installer/recompiler une version compatible avant de continuer.')
def rounded(snapshot,conf):
    supported(); b=snapshot([conf/'kwinrc'])
    for k,v in ROUND.items(): run('kwriteconfig6','--file',str(conf/'kwinrc'),'--group','Round-Corners','--key',k,v)
    run('kwriteconfig6','--file',str(conf/'kwinrc'),'--group','Plugins','--key',EFFECT+'Enabled','true')
    run('busctl','--user','call','org.kde.KWin','/KWin','org.kde.KWin','reconfigure')
    run('busctl','--user','call','org.kde.KWin','/Effects','org.kde.kwin.Effects','loadEffect','s',EFFECT)
    loaded=output('busctl','--user','get-property','org.kde.KWin','/Effects','org.kde.kwin.Effects','loadedEffects')
    if EFFECT not in loaded: raise RuntimeError('Effet non chargé. Sauvegarde : '+str(b))
    print('Rounded Corners chargé ; sauvegarde :',b)
def validate_assets(pairs):
    for src,dst in pairs:
        p=ROOT/src
        if not p.exists(): raise RuntimeError('Source absente : '+str(p))
        if p.is_symlink(): raise RuntimeError('Source principale symbolique refusée : '+str(p))
        if p.is_dir():
            for f in p.rglob('*'):
                if f.is_symlink() and (not f.exists() or not f.resolve().is_relative_to(p.resolve())): raise RuntimeError('Lien externe ou cassé : '+str(f))
                if not f.is_symlink() and not (f.is_file() or f.is_dir()): raise RuntimeError('Fichier spécial refusé : '+str(f))
def ply_check():
    require('sudo','plymouth-set-default-theme','mkinitcpio','lsinitcpio')
    hooks=Path('/etc/mkinitcpio.conf').read_text()
    if not re.search(r'^\s*HOOKS\s*=\s*\([^)]*\bplymouth\b',hooks,re.M): raise RuntimeError('Hook plymouth absent de la configuration principale ; installation manuelle nécessaire.')
    if 'splash' not in Path('/proc/cmdline').read_text().split(): raise RuntimeError('Paramètre splash absent ; aucun changement effectué.')
    if not list(Path('/etc/mkinitcpio.d').glob('*.preset')): raise RuntimeError('Aucun preset mkinitcpio.')
    validate_assets([PLY])
def login_check():
    require('sudo','kcmshell6','systemctl')
    if output('systemctl','show','display-manager','-p','Id','--value')!='plasmalogin.service': raise RuntimeError('Plasma Login Manager non détecté.')
    validate_assets(LOGIN)
def system_backup(pairs,kind,old=None):
    b=BASE/(kind+'-'+datetime.datetime.now().strftime('%Y%m%d-%H%M%S-%f'))
    sudo('install','-d','-m','0700',BASE,b)
    for i,(_,dest) in enumerate(pairs):
        if subprocess.run(['sudo','test','-e',dest]).returncode==0 or subprocess.run(['sudo','test','-L',dest]).returncode==0: sudo('cp','-a','--',dest,b/str(i))
    if old is not None: subprocess.run(['sudo','tee',str(b/'previous-theme')],input=old+'\n',text=True,stdout=subprocess.DEVNULL,check=True)
    sudo('touch',b/'complete')
    print('Sauvegarde système :',b,flush=True); return b
def deploy(pairs):
    for src,dest in pairs:
        sudo('mkdir','-p',Path(dest).parent)
        sudo('rm','-rf','--',dest)
        sudo('cp','-a','--',ROOT/src,dest)
        sudo('chown','-hR','root:root',dest)
def restore_system(path):
    b=Path(path)
    if b.parent!=BASE or not re.fullmatch(r'(plymouth|login)-\d{8}-\d{6}-\d{6}',b.name): raise RuntimeError('Chemin de sauvegarde système invalide.')
    sudo('test','-f',b/'complete')
    isply=b.name.startswith('plymouth-'); pairs=[PLY] if isply else LOGIN
    if isply:
        require('plymouth-set-default-theme','mkinitcpio')
        old=output('sudo','cat',str(b/'previous-theme'))
        if not re.fullmatch(r'[A-Za-z0-9_.-]+',old) or old not in output('plymouth-set-default-theme','-l').splitlines(): raise RuntimeError('Ancien thème indisponible.')
    for i,(_,dest) in enumerate(pairs):
        sudo('rm','-rf','--',dest)
        if subprocess.run(['sudo','test','-e',str(b/str(i))]).returncode==0 or subprocess.run(['sudo','test','-L',str(b/str(i))]).returncode==0: sudo('cp','-a','--',b/str(i),dest)
    if isply:
        sudo('plymouth-set-default-theme',old); sudo('mkinitcpio','-P')
    else: print('Restaurer aussi les préférences de connexion via le module KDE si elles ont été modifiées manuellement.')
    print('Restauration système terminée.')
def plymouth():
    ply_check(); old=output('plymouth-set-default-theme')
    if not re.fullmatch(r'[A-Za-z0-9_.-]+',old): raise RuntimeError('Thème précédent indéterminé.')
    if input('Modifier le thème de démarrage et reconstruire tous les initramfs ? Taper OUI : ')!='OUI': raise RuntimeError('Annulé')
    b=system_backup([PLY],'plymouth',old)
    try:
        deploy([PLY]); sudo('plymouth-set-default-theme','cachyos-premium'); sudo('mkinitcpio','-P')
    except BaseException:
        print('Échec. Ne pas redémarrer. Tentative de restauration :',b,flush=True)
        restore_system(b); raise
    print('Plymouth installé. Vérifier au prochain démarrage ; restauration : ./install.sh --restore-system',b)
def login():
    login_check()
    if input('Installer les ressources graphiques globales ? Taper OUI : ')!='OUI': raise RuntimeError('Annulé')
    b=system_backup(LOGIN,'login')
    try: deploy(LOGIN)
    except BaseException: restore_system(b); raise
    print('Ressources globales installées. Sauvegarde :',b)
    print('Ouvrir kcmshell6 kcm_plasmalogin, appliquer la configuration Plasma et choisir le fond CachyOS Premium. Aucun changement de PAM ou de connexion automatique.')
