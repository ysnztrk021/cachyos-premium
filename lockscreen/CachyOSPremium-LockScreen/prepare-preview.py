#!/usr/bin/env python3
import hashlib, json, os, shutil, tempfile
from pathlib import Path
base = Path(__file__).resolve().parent
source = Path('/usr/share/plasma/shells/org.kde.plasma.desktop')
plugin = 'org.cachyos.premium.lockpreview11'
parent = Path(os.environ.get('XDG_DATA_HOME') or Path.home()/'.local/share')/'plasma/shells'
target = parent/plugin
manifest = json.loads((base/'original-sha256.json').read_text())
for name, digest in manifest.items():
    p = source/'contents/lockscreen'/name
    if hashlib.sha256(p.read_bytes()).hexdigest() != digest:
        raise SystemExit('Version native différente : '+name+' ; arrêt sans modification.')
if target.exists() or target.is_symlink():
    raise SystemExit('Le dossier de prévisualisation existe déjà : '+str(target))
parent.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='.premium-preview-', dir=parent) as tmp:
    stage = Path(tmp)/plugin
    shutil.copytree(source, stage, symlinks=False)
    metadata = stage/'metadata.json'
    data = json.loads(metadata.read_text())
    data['KPlugin']['Id'] = plugin
    data['KPlugin']['Name'] = 'CachyOS Premium LockScreen Preview 1.1'
    metadata.write_text(json.dumps(data, ensure_ascii=False, indent=2)+'\n')
    for name in ('MainBlock.qml', 'LockScreenUi.qml'):
        shutil.copyfile(base/'lockscreen'/name, stage/'contents/lockscreen'/name)
    stage.rename(target)
print('Shell de test créé : '+str(target))
print('Aucun réglage de la session ni fichier système modifié.')
