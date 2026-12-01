#!/bin/bash

## rsync -vP file.txt user@host:/remote/dir/

# run from scs-cm2 
 rsync  -aurtxHD --delete-after --exclude='.snapshot' scs-cm.lbl.gov:/remote/cfengine/  /remote/cfengine 
 rsync  -aurtxHD --delete-after --exclude='.snapshot' scs-cm.lbl.gov:/vol/csd-11/       /vol/csd-11 


exit 007

## sync condostoreate spssv1 to v2    2023.1221   m4_s2 on exa4 10G

## run as root on exa4, inside a screen session, so that ssh timeout doesn't kill rsync
## bash -x rsync_exa.sh 2>&1 | tee rsync_exa.TEEOUT.2024.0130

## before final rsync, add --delete_flag
## things would be in .snapshot, but that provide a safe in case used flag wrong (not likely, not sure why i am so paranoid)

#   remember:
#              rsync -av /src/foo    /dest                  # **<<**
#              rsync -av /src/foo/   /dest/foo              
#              rsync -av /global/home/users/   /home/    

#              rsync -av /src/foo/   /dest/foo/ ???   recommended by jw/wf, works if destination foo/ already exist
# trying this eg on bofh to copy dir content but change the dir name, thus / in both src and dst
# rsync -vaurtxHD  --exclude=.snapshot  ~/mnt/brc-gs/guatemala_amr/assembled-sequences_sn/                              /mnt/scientific_home/tin/tin-git-SL/guatemala_amr/assembled-sequences_sn_MANUAL_DUP_5/   # ~4G expected



