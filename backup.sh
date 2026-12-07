#!/bin/bash
set -uo pipefail

DATE="05.09.2026"
DISTRO="Arch"
FOLDER="${DATE} - ${DISTRO}"
RED="/run/media/catalin/wd red/distohop/${FOLDER}"

EXCLUDES=(
  --exclude='*/node_modules'
  --exclude='*/.venv'
  --exclude='*/target'
  --exclude='*/__pycache__'
  --exclude='*/build'
  --exclude='*/dist'
  --exclude='*/.tox'
  --exclude='*/.git'
  --exclude='*/.cache'
  --exclude='exp/helix/runtime/'
  --exclude='exp/helix/target/'
  --exclude='exp/later/tmp/'
  --exclude='.config'
  --exclude='.ssh'
  --exclude='.gnupg'
  --exclude='.gitconfig'
)

# Step 1: Copy home to WD Red (excluding dotfiles we'll rename)
mkdir -p "${RED}"

rsync -aAXv --progress "${EXCLUDES[@]}" \
  ~/Documents ~/Pictures ~/Music ~/books ~/manwa \
  ~/dev ~/work ~/source ~/exp ~/w ~/gamedev ~/scripts \
  ~/Downloads ~/Postman ~/JoplinBackup ~/Calibre\ Library \
  ~/opencode.json \
  "${RED}/"

# Step 2: Copy dotfiles with dot prefix stripped
rsync -aAXv --progress ~/.config/ "${RED}/config/"
rsync -aAXv --progress ~/.ssh/ "${RED}/ssh/"
rsync -aAXv --progress ~/.gnupg/ "${RED}/gnupg/"
cp ~/.gitconfig "${RED}/gitconfig"

echo "Step 1 done - WD Red"

# Step 3: Sync to WD Green
sudo mkdir -p "/run/media/catalin/WD Green/distohop/${FOLDER}"
sudo rsync -aAXv --progress "${RED}/" "/run/media/catalin/WD Green/distohop/${FOLDER}/"

echo "Step 2 done - WD Green"

# Step 4: Sync to backup
mkdir -p "/run/media/catalin/backup/distohop/${FOLDER}"
rsync -aAXv --progress "${RED}/" "/run/media/catalin/backup/distohop/${FOLDER}/"

echo "Step 3 done - backup"
echo ""
echo "All done:"
echo "  ${RED}"
echo "  /run/media/catalin/WD Green/distohop/${FOLDER}"
echo "  /run/media/catalin/backup/distohop/${FOLDER}"
