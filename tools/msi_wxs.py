#!/usr/bin/env python3
"""Génère le fichier WiX (.wxs) de l'installateur MSI à partir du dossier Windows exporté.
Usage : msi_wxs.py <dossier-windows> <version>  > sorne.wxs"""
import os, sys, uuid
from xml.sax.saxutils import quoteattr as q

src, version = sys.argv[1], sys.argv[2]
NS = uuid.UUID('6f0e4b0e-2b1c-4c51-9a0b-7c7f3d1a5e11')  # espace de noms fixe : GUID stables d'une version à l'autre
UPGRADE = 'B7E0C1A4-5D2F-4E8B-9C3A-1F6D2E8A4B90'      # ne jamais changer : permet les mises à jour en place
gid = lambda s: str(uuid.uuid5(NS, s)).upper()

ids, comps, n = [], [], 0
def tree(rel):
    global n
    out = []
    full = os.path.join(src, rel)
    for name in sorted(os.listdir(full)):
        r = os.path.join(rel, name) if rel else name
        p = os.path.join(src, r)
        if os.path.isdir(p):
            n += 1
            out.append(f'<Directory Id="D{n}" Name={q(name)}>' + ''.join(tree(r)) + '</Directory>')
        else:
            n += 1
            cid = f'C{n}'
            comps.append(cid)
            extra = ''
            if name == 'Sorne.exe':
                extra = ('<Shortcut Id="StartMenuShortcut" Directory="ProgramMenuFolder" Name="La Part du silence" '
                         'WorkingDirectory="INSTALLDIR" Icon="Sorne.ico" Advertise="yes"/>'
                         '<Shortcut Id="DesktopShortcut" Directory="DesktopFolder" Name="La Part du silence" '
                         'WorkingDirectory="INSTALLDIR" Icon="Sorne.ico" Advertise="yes"/>')
            out.append(f'<Component Id="{cid}" Guid="{gid(r)}" Win64="yes">'
                       f'<File Id="F{n}" Source={q(p)} KeyPath="yes"/>{extra}</Component>')
    return out

body = ''.join(tree(''))
exe = os.path.join(src, 'Sorne.exe')
print(f'''<?xml version="1.0" encoding="utf-8"?>
<Wix xmlns="http://schemas.microsoft.com/wix/2006/wi">
 <Product Id="*" Name="La Part du silence" Language="1036" Codepage="1252" Version="{version}"
          Manufacturer="clem-pnt" UpgradeCode="{UPGRADE}">
  <Package InstallerVersion="500" Compressed="yes" InstallScope="perMachine"
           Description="La Part du silence {version}" Comments="Jeu d'horreur et d'énigmes" Manufacturer="clem-pnt"/>
  <MajorUpgrade DowngradeErrorMessage="Une version plus récente de La Part du silence est déjà installée."/>
  <Media Id="1" Cabinet="sorne.cab" EmbedCab="yes"/>
  <Icon Id="Sorne.ico" SourceFile={q(exe)}/>
  <Property Id="ARPPRODUCTICON" Value="Sorne.ico"/>
  <Property Id="ARPURLINFOABOUT" Value="https://github.com/clem-pnt/the-library"/>
  <Directory Id="TARGETDIR" Name="SourceDir">
   <Directory Id="ProgramFiles64Folder">
    <Directory Id="INSTALLDIR" Name="La Part du silence">{body}</Directory>
   </Directory>
   <Directory Id="ProgramMenuFolder"/>
   <Directory Id="DesktopFolder"/>
  </Directory>
  <Feature Id="Jeu" Title="La Part du silence" Level="1">
   {''.join(f'<ComponentRef Id="{c}"/>' for c in comps)}
  </Feature>
 </Product>
</Wix>''')
