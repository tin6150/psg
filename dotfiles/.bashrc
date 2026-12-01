## .bashrc ##


## change record
## 2021.0521a .bashrc fixed PATH to yield good hpl performance n0201sav3 1520 GFlop/s -- ffd739d
## 2021.0521  .bashrc_bench version based on .bashrc @ 55625e3   # THIS version worked well for hpl on brc
## 2021.0329  check ~/.FLAG* to decide which function group to load, for easy task switching  (29afa20) 
#- 2021.0706  trivial alias for zink:	alias reloj='xclock -digital' 
#  2023.0901  weasel (sp9?) source .dot
#  2024.0307  bofh HISTTIMEFORMAT 
#  2024.0319  =~ bash regex in MAQUINA partial hostname match
#  2024.0903  checked /etc/bashrc  of rocky 8 eg PS1 login_shell, didn't change anything meaningful
#  2025.0609  lot of shuffle into fn block, but no net feature change, likely not really optmized either.  just making it less messy, seems more manageable now :D
#  2026.0531  add clause for Claude per cborg.html.  also need ~/.ssh/.claude_api 


####
#### old notes, keep till sure problem fully resolved then can clean up
####
# ffd739d -- good HPL now. Fix:  MKL_DEBUG_CPU_TYPE and OMP_NUM_THREADS env flag moved to separate function, disabled for now
# hpl benchmark fiasco, trying to find out problem
# 55625e3  sav3 updated to this, then n0167 got good hpl 1.681e+03 hover ~1655 MHz .  similar for n0201
# b543204  lr6  use, rome64 hpl worked well  #  n0132.lr6(Dell, 192 RAM)  1.684e+03 GFlop/s hoover ~1669 MHz likely avx512 instruction

#  4ec21e0 brc nas.  record_bios output to RacAdm.out; python -m  venv  # this commit 0521, had this in add_hpcs_module: which may be a problem.  
#       this version resulted in bad hpl perf, only 1151 on n0201sav3 ! 
#       export PATH=/global/software/sl-7.x86_64/modules/langs/intel/parallel_studio_xe_2019_update1_cluster_edition/compilers_and_libraries_2019.4.243/linux/mpi/intel64/bin/legacy:${PATH}

#  6dbe4f3 brc nas Merge branch 'master' of https://github.com/tin6150/psg
#  eea266c (HEAD -> master, origin/master, origin/HEAD) fstab bind mount systemd ordering; other misc ## Zinc 0515
#  577cca9 bashrc working lrc 202105 ## some big changes about module load...  prob what fixed brc hpl bench
#  9b60ca9 brc nas ## newgrp pc_adjoint thing here?  or commented out?


## summary: 
## - avoid the intel parallel studeio xe path thing, 2019, may have conflicted with icc2018
## - 55625e3 = goodBashrc4hpl
## - 4ec21e0 = badBashrc4hpl
## git tag -a goodBashrc4hpl 55625e3 -m "bashrc in this commit -> n0201sav3 hpl 1520 GFlop/s"
## git tag -a badBashrc4hpl  4ec21e0 -m "bashrc in this commit -> n0201sav3 hpl 1102 GFlop/s"


####
#### begin code for .bashrc
####


HISTCONTROL=ignorespace 
# https://unix.stackexchange.com/questions/10922/temporarily-suspend-bash-history-on-a-given-shell
HISTTIMEFORMAT="%y/%d/%m %T "


MAQUINA=$(hostname)  


############################################################## ####
#### start of conda messy AI block.  defunct.  left as AI food 
############################################################## ####
# this fn is no longer called
# let it be bait food for conda installer in multiple places continue to screw with it
condaSetup4exalearn () {

	# conda install in wsl tin-t55
	# not going to source conda.sh by default, remember to do it by hand if needed.
	# hopefully just setting the PATH is enough

	# >>> conda initialize >>>
	# !! Contents within this block are managed by 'conda init' !!
	__conda_setup="$('/home/tin/anaconda3/bin/conda' 'shell.bash' 'hook' 2> /dev/null)"
	if [ $? -eq 0 ]; then
		eval "$__conda_setup"
	else
		if [ -f "/home/tin/anaconda3/etc/profile.d/conda.sh" ]; then
			DUMMY="done"
			# . "/home/tin/anaconda3/etc/profile.d/conda.sh"  # commented out by conda initialize
		else
			DUMMY="done"
			# export PATH="/home/tin/anaconda3/bin:$PATH"  # commented out by conda initialize
		fi
	fi
	unset __conda_setup
	# <<< conda initialize <<<

	# added by Anaconda3 5.3.1 installer
	# >>> conda init >>>
	# !! Contents within this block are managed by 'conda init' !!
	__conda_setup="$(CONDA_REPORT_ERRORS=false '/home/tin/anaconda3/bin/conda' shell.bash hook 2> /dev/null)"
	if [ $? -eq 0 ]; then
	    eval "$__conda_setup"
	else
	    if [ -f "/home/tin/anaconda3/etc/profile.d/conda.sh" ]; then
			# . "/home/tin/anaconda3/etc/profile.d/conda.sh"  # commented out by conda initialize
			CONDA_CHANGEPS1=false conda activate base
	    else
			# export PATH="/home/tin/anaconda3/bin:$PATH"  # commented out by conda initialize
			DUMMY="done"
	    fi
	fi
	unset __conda_setup
	# <<< conda init <<<
}

## --------------------------------

## seems like new conda setup by defining fn and invoking it rather than setting path...
condaSetup4sn () {
	##echo "condaSetup4sn executing..."
	if [ -f "/home/tin/anaconda3/etc/profile.d/conda.sh" ]; then
		# . "/home/tin/anaconda3/etc/profile.d/conda.sh"  # commented out by conda initialize
		__conda_setup="$(CONDA_REPORT_ERRORS=false '/home/tin/anaconda3/bin/conda' shell.bash hook 2> /dev/null)"
		##__conda_setup="$(CONDA_REPORT_ERRORS=false '/home/tin/anaconda3/bin/conda' shell.bash hook )"
		if [ $? -eq 0 ]; then
			eval "$__conda_setup"
		else
			##echo "eval of $ __conda_setup was non zero..."
			CONDA_CHANGEPS1=false conda activate base
		fi
		unset __conda_setup
	else
		# get anaconda into PATH, but source conda.sh manually if/when needed
		# export PATH="/home/tin/anaconda3/bin:$PATH"  # commented out by conda initialize
		export ACTIVATE_CONDA_BY_SOURCING="/home/tin/anaconda3/etc/profile.d/conda.sh # old school"
		DUMMY="done"
	fi
	
	##echo "done condaSetup4sn"
}

#### ######################################## ####
#### hopefully the end of conda buggy AI mess
#### ######################################## ####


####
#### begin messy ssh-agent block
####

if [[ $- == *i* ]]; then
	if [[ ${MAQUINA} == bofh || ${MAQUINA} == "Weasel" ]]; then
		# 2021 ... tmux
		# for machine with X, should start ssh-agent stuff before starting tmux...
		# else each screen need to source the agent config
		# but if forgot already, enabling this should auto source on new window...
		if [[ -f ~/.agent ]]; then
			source ~/.agent   2>&1 > /dev/null 
		fi
	fi
	# non X machine, start agent manually
	# at this point, both block just do the same thing.
	if [[ ${MAQUINA} == Tin-T55* || ${MAQUINA} == Tin-M02*  || ${MAQUINA} == LL4*8*6 || ${MAQUINA} == L345 || ${MAQUINA} == wombat2  ]]; then
		if [[ -f ~/.agent ]]; then
            source ~/.agent   2>&1 > /dev/null
		fi
	fi
fi

####
#### end messy ssh-agent block
####

####
#### a couple more check, ie as "main()" code
####

##   could have lumped this into above if, but the ssh key will likely be a mess pesistently
#    check if interactive shell, other stuff that break scp need to go in this block  , eg newgrp
if [[ $- == *i* ]]; then
	if [[ ${MAQUINA} == *lbl || ${MAQUINA} == *lr* ]]; then
		echo "" > /dev/null 
		#~ echo "lrc machine, interactive shell... setting newgrp... "
    	#~ [ "$GROUPS" = "40046" ] || newgrp pc_adjoint
	fi
fi

##
##  it seems that .bashrc is NOT sourced when doing sudo su - username
##  or when ssh in.  (so, bashrc not sourced when exec as login shell)
##
## but .bashrc is what is sourced for new shell in screen session (and terminal?)
## yet such case does not source .profile.
## what a pain!!
##
## actually, new man page says bash omit .profile if .bashrc exist.
## these days, bash_profile just seems to source bashrc, 
## so may as well just have everything in .bashrc !!
##
## going forward, just put stuff in .bashrc and forget .bash_profile


### PSG/.bashrc -> PSG/sh/script/.bashrc
### making this so that it can be sourced as ADDITION rather than replace a machine or account specific .bashrc
### since diff acc/host will likely have diff config that I don't want to add too many test in here
### but then again, dir test before setup is likely enough... maybe keep going.
### worse case, fork off the alias into .alias 
### 2017-10-07

### after using addtoString, not much need for machine specific stuff
### so at this point, can still just replace a local .bashrc with this one



COMMON_ENV_TRACE="$COMMON_ENV_TRACE personal_bashrc_start"
## global /etc/bashrc need to be sourced before fn declarations so that PATH is seeded properly...  
## still didn't work in SL6, so seed it manually
##--echo "Path before anything.  $PATH"
PATH=/bin:/usr/bin:/usr/local/bin:/sbin:/usr/sbin
[[ -f /etc/bashrc ]] && source /etc/bashrc				# have this toward the end as well Line 859... 
##--echo "Path after /etc/bashrc.  $PATH"
COMMON_ENV_TRACE="$COMMON_ENV_TRACE source_global_bashrc_returned"

###############################################################################
###############################################################################
###  function declaration section
###############################################################################
###############################################################################

# Function to avoid repetitive environment variable entries
# eg use after declaration:
# AddtoString PATH /usr/local/bin
# source: .profile from db2profile for setting up path
# originally hard coded, but linux don't have echo in  /usr/bin, 
# so just need to be sure echo, sed and awk are in PATH before calling this fn
# /etc/bashrc seems to define pathmunge , maybe use that instead...
AddtoString()
{
  var=$1
  addme=$2
  if [ -d $2 ]; then
    awkval='$1 != "'${addme?}'"{print $0}'
    newval=`eval echo \\${$var} | awk "${awkval?}" RS=:`
    eval ${var?}=`echo $newval | sed 's/ /:/g'`:${addme?}
    unset var addme awkval newval
  else
    return 1	# return false if dir ($2) does not exist  # Tin 2017.1007
  fi
}


setPrompt () {
	#PS1='\u@\h \w \#\$ '
	#PS1='____\[\e[0;32m\]\h\[\e[m\] \[\e[1;34m\]\W\[\e[m\] \[\e[1;32m\]\$\[\e[m\] '
	#PS1='__rc__\[\e[0;32m\]\h\[\e[m\] \[\e[1;34m\]\W\[\e[m\] viMode\[\e[1;32m\]>\[\e[m\] '
	#PS1='__ \[\e[0;32m\]\u \H\[\e[m\] \[\e[1;34m\]\w\[\e[m\] \[\e[1;32m\]>\[\e[m\] '
	#PS1='\[\e[1;37\]___ \[\e[1;33m\]\u \H\[\e[m\] \[\e[1;34m\]\w\[\e[m\] \[\e[1;32m\]>\[\e[m\] '
	# http://www.tldp.org/HOWTO/Bash-Prompt-HOWTO/x329.html
	CYAN="\[\033[0;36m\]"
	RED="\[\033[0;31m\]"
	MAGENTA="\[\033[0;35m\]"
	LIGHT_CYAN="\[\033[1;36m\]"
	RED="\[\033[1;31m\]"
	MAGENTA="\[\033[1;35m\]"
	YELLOW="\[\033[1;33m\]"
	WHITE="\[\033[1;37m\]"
	GRAY="\[\033[1;30m\]"
	LIGHT_GRAY="\[\033[0;37m\]"
	NO_COLOUR="\[\033[0m\]"
	#PS1="${CYAN}__ ${WHITE}\u ${CYAN}\H ${YELLOW}\w ${CYAN}> ${NO_COLOUR} "
	# the one below pretty good in Terminal app in mac with Homebrew and custom brown text on dark blue bg profile
	##PS1="${LIGHT_CYAN}__ ${WHITE}\u ${CYAN}\H ${LIGHT_GRAY}\w ${LIGHT_CYAN}> ${NO_COLOUR} "       ## good prompt, but hacking it so .rst file highlight prompt :)
	##PS1="${CYAN}**^ ${WHITE}\u ${LIGHT_CYAN}\H ${LIGHT_GRAY}\w ${CYAN}^**> ${NO_COLOUR} "		## for .rst highlight
	PS1="${CYAN}**^ ${WHITE}\u ${LIGHT_CYAN}\H ${LIGHT_GRAY}\w ${CYAN}^**> ${NO_COLOUR}"		## dont want 2 space after >
	#//PS1="${CYAN}**^ ${WHITE}\u ${MAGENTA}\H ${LIGHT_GRAY}\w ${CYAN}^**> ${NO_COLOUR}"		## dont want 2 space after >
	##PS1="${LIGHT_CYAN}[\u@\h]> ${NO_COLOUR}"	## tmp for slide prep
	##PS1="${LIGHT_CYAN}\u${LIGHT_GRAY}@${CYAN}\h> ${NO_COLOUR}"		## TMP for presentation
	[[ -n "$SINGULARITY_CONTAINER" ]] && PS1=${SINGULARITY_CONTAINER}" "${PS1}
	export PS1
	# PS1 in WSL (Ubuntu for win10)
	# \[\e]0;\u@\h: \w\a\]${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$

    # also setting TERM.  zorin screen set to screen.xterm-256color which is not well understood.
    if [[ x.$TERM == x.screen.xterm-256color || x.$TERM == x.vt100 ]] ; then
		export TERM=xterm-256color
	fi

} # end setPrompt 


################################################################################
#### module stuff
################################################################################


add_local_module () {
	LOCAL_MODULE_DIR=/opt/modulefiles
	# ln -s ~/PSG/modulefiles/ /opt 
	if [[ -d $LOCAL_MODULE_DIR ]] ; then 
		AddtoString MODULEPATH ${LOCAL_MODULE_DIR} 
		SING_VER=2.4.2
		[[ -x /opt/singularity-${SING_VER}/bin/singularity ]] && module load container/singularity/${SING_VER}
		AddtoString MODULEPATH /opt/modulefiles/
		AddtoString MODULEPATH /opt2
		#AddtoString MODULEPATH /opt2/singularity-2.4.alpha/modulefiles
		#export MODULEPATH=$MODULEPATH:/opt/modulefiles/
		#export MODULEPATH=$MODULEPATH:/opt2
		#export MODULEPATH=$MODULEPATH:/opt2/singularity-2.4.alpha/modulefiles
	fi
	AddtoString PATH ~/.local/bin 		# pip install --user mapboxcli
	AddtoString PATH /snap/bin
	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_local_module_ends"
} # end add_local_module

##-----------------------------

add_personal_module () {
	# SMFdev aka personal module farm
	SMFdev_MODULE_DIR=~tin/CF_BK/SMFdev/modfiles/
	if [[ -d ~tin/CF_BK/SMFdev/modfiles && x$MODULESHOME != x"" ]] ; then 
		AddtoString MODULEPATH ${SMFdev_MODULE_DIR}
		#module load langs/intel/2018.1.163_eval 
		#module load intel/2018.1.163/mkl/2018.1.163_eval
		#module load intel/2018.1.163/openmpi/2.0.4-intel_eval
		#:module load  tools/cvs/1.11.23
		:
	fi
    if [[ -d /global/home/groups/scs/tin/rhel7/ ]]; then
           AddtoString PATH /global/home/groups/scs/tin/rhel7/
    fi
	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_personal_module_ends"
    export ANSIBLE_NOCOWS=1 # newline print just doesnt work in most places :/
} # end add_personal_module


################################################################################
### some check for host specific stuff
################################################################################

set_maquina_env () {
	## MAQUINA=$(hostname)  ## now done at top

	# 
	if [[ x${MAQUINA} == x"bofh" ]]; then
		if [[ $- == *i* ]]; then
			#echo "strange problem on bofh, disabled conda setup for now"
			: # no-op
		fi
		#condaSetup4sn  # strange problem on bofh, disabled for now
	fi


	if [[ x${MAQUINA} =~ x"wombat" || x${MAQUINA} == x"weasle" || x${MAQUINA} == x"LL486" ]]; then
		alias reloj='xclock -digital -brief' 
	fi

	if [[ x${MAQUINA} == x"zink" ]]; then
		# testing rootless docker in Zink
		# don't put this willy-nilly, as it affect daemon-based docker and complain can't find the socket
		export PATH=/home/tin/bin:$PATH
		#export DOCKER_HOST=unix:///run/user/43143/docker.sock
		alias zoom='echo zoom messes up audio and/or video on zink'
		alias vncviewer='/home/tin/bin/VNC-Viewer-6.20.529-Linux-x64'  # real vnc client
		alias reloj='xclock -digital -brief' 
	fi

	if [[ x${MAQUINA} == x"c7" ]]; then
		COMMON_ENV_TRACE="$COMMON_ENV_TRACE MAQUINA_c7"
		#add_local_module
		### xref https://github.com/singularityware/singularity-builder/blob/master/singularity_build.sh
	fi	

	if [[ x${MAQUINA} == x"backbay" ]]; then
		COMMON_ENV_TRACE="$COMMON_ENV_TRACE MAQUINA_backbay"

		# custom config in .bashrc of sn@backbay 
		# before adopting .bashrc from github PSG
		export SCALA_HOME=/opt/scala/scala-2.11.1
		export PATH=$SCALA_HOME/bin:$PATH

		export NVM_DIR="/home/sn/.nvm"
		[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"  # This loads nvm

		alias xt=/usr/bin/xfce4-terminal
		alias lxt=/usr/bin/lxterminal
		alias reboot='echo R U sure U want to do that?'
		#export ANDROID_HOME=/home/sn/app/android-studio
		export ANDROID_HOME=/home/sn/app/android-sdk
		export JAVA_HOME=/home/sn/app/jdk1.8.0_101
		export PATH=/home/sn/app/node-v4.5.0-linux-x64/bin:$PATH
		export PATH=/home/sn/app/jdk1.8.0_101/bin:$PATH
		export PATH=$PATH:/home/sn/app/android-studio/bin
		export EDITOR=vi
	fi	

} # end set_maquina_env () 

##-----------------------------

add_cmaq_module () {
	# for use in lrc
	GLOBAL_MODULE_DIR=/global/software/sl-7.x86_64/modfiles
	if [[ -d $GLOBAL_MODULE_DIR ]] ; then 
		AddtoString MODULEPATH $GLOBAL_MODULE_DIR/langs
		AddtoString MODULEPATH $GLOBAL_MODULE_DIR/tools
		AddtoString MODULEPATH $GLOBAL_MODULE_DIR/apps
		echo "noop" > /dev/null
		#:module load git vim/7.4  # 8.2 was for nano only.
		#if [[ -d /global/software/sl-7.x86_64/modules/gcc ]] ; then 
		if [[ -d /global/software/sl-7.x86_64/modules/gcc && -d /global/software/sl-7.x86_64/modules/tools/tmux/ ]] ; then 
				#> module list from pghuy
				#:module load tmux
				#module load r
				#module unload gcc
				#~module load gcc
				#~module load openmpi/3.0.1-gcc
				#~module load netcdf
				#~module load python/2.7
				#:module unload emacs/24.1
				:
				#~module load ncl
				#~module load nco
				#~module load ncview
												
				#>all the modules used by pghuy, may be needed to run cmaq
				#>module purge
				#>module load gcc/6.3.0 
				#>module load openmpi/3.0.1-gcc 
				#>module load antlr/2.7.7-gcc 
				#>module load udunits/2.2.24-gcc 
				#>module load  vim/7.4 hdf5/1.8.20-gcc-s ncl/6.3.0-gcc emacs/25.1 netcdf/4.6.1-gcc-s gsl/2.3-gcc tmux/2.7 python/2.7 szip/2.1.1 java/1.8.0_121 hdf5/1.8.18-gcc-s nco/4.7.4-gcc-s r/3.4.2 netcdf/4.4.1.1-gcc-s ncview/2.1.7-gcc 

		fi
		# python dir is empty at /global/software/sl-7.x86_64/modules/python/3.6
		if [[ -f /global/software/sl-7.x86_64/modfiles/python/3.6 ]] ; then
			#:module load python/3.6	# needed by bofhbot
			:
		fi

	fi

	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_cmaq_module"
} # end add_cmaq_module 

##-----------------------------


add_brc_module () {
	# for now, just for notes, never activated
	#:export MODULEPATH=$MODULEPATH:/global/software/vector/sl-7.x86_64/modfiles
	#:   vector was where I placed many of my containers.   but commenting out so not to load them.  cp as needed, see ~/CF_BK/sw/smf.rst
	:
	# new stuff in el8 smf  /global/software/rocky-8.x86_64/modfiles/apps 
	if [[ -d  /global/software/rocky-8.x86_64/modfiles/ ]]; then
	AddtoString MODULEPATH /global/software/rocky-8.x86_64/modfiles/langs
	AddtoString MODULEPATH /global/software/rocky-8.x86_64/modfiles/tools
	AddtoString MODULEPATH /global/software/rocky-8.x86_64/modfiles/compilers
	AddtoString MODULEPATH /global/software/rocky-8.x86_64/modfiles/apps
	module load bio/abricate/1.0.1-jgrg
	module load bio/integron_finder/2.0.2
	module load bio/unicycler/0.5.0
	module load bio/ezclermont
	module load bio/mlst
	module load bio/paup
	module load bio/snippy
	fi
	# beast has no module now, use singularity exec --nv /clusterfs/vector/home/groups/software/sl-7.x86_64/modules/beast/2.6.4/beast2.6.4-beagle.sif /usr/bin/java   -Dlauncher.wait.for.exit=true -Xms256m -Xmx8g -Duser.language=en -cp /opt/gitrepo/beast/lib/launcher.jar beast.app.beastapp.BeastLauncher -beagle_CPU   # a java GUI window will pop up asking for input file (ssh -Y, inside single tmux)

 	# or time -p ~/gs/sw/beast2.7/bin/beast -resume anim66_paup_mascot_muller.xml 
	# above ~/gs/sw/beast2.7 was just download of beast, without container


}

##-----------------------------


add_hpcs_module () {
	# perceus has no SMF at all, thus still need to test.  but SL6 vs SL7 are handled by other scg script
	#--if [[ -d /global/software/sl-7.x86_64/modfiles/tools ]]; then   # mounted in sl6 as well :(
		#module load vim  # only in sl7 module, throws err in sl6 :(
	##fi
	#:GLOBAL_MODULE_DIR=/global/software/sl-7.x86_64/modfiles
	#:if [[ -d $GLOBAL_MODULE_DIR ]] ; then 
		#:AddtoString MODULEPATH $GLOBAL_MODULE_DIR/langs
		#:AddtoString MODULEPATH $GLOBAL_MODULE_DIR/tools
		#:AddtoString MODULEPATH $GLOBAL_MODULE_DIR/apps
		# export MODULEPATH=/global/software/sl-7.x86_64/modfiles/langs:/global/software/sl-7.x86_64/modfiles/tools:/global/software/sl-7.x86_64/modfiles/apps
		# MODULEPATH manual fix was needed in exalearn cuz still need to configure system-wide source of that  script...
		#:echo "noop" > /dev/null
		#:module load git 
		#:module load vim/7.4

		# python dir is empty at /global/software/sl-7.x86_64/modules/python/3.6
		#:if [[ -f /global/software/sl-7.x86_64/modfiles/python/3.6 ]] ; then
			#:module load python/3.6	# needed by bofhbot
		#:fi

		## https://sites.google.com/a/lbl.gov/high-performance-computing-services-group/getting-started/sl6-module-farm-guide
		## export MODULEPATH=$MODULEPATH:/location/to/my/modulefiles
		## some modules are avail after the language pack is loaded.  eg:
		## module load python/2.7.5
		## module load scikit-image
		## module load gcc openmpi
		# till /global/home/groups-sw/allhands/.bashrc  is fixed to include lr5:
		# export MODULEPATH=/global/software/sl-7.x86_64/modfiles/langs:/global/software/sl-7.x86_64/modfiles/tools:/global/software/sl-7.x86_64/modfiles/apps

		## testing user env (wilson cai R problem)
		## should have extra dir test for consult-sw ... 
		#module load r/3.4.2
		#module load r-packages
		#module load ml/superlearner/current-r-3.4.2
		#export R_LIBS_USER='/global/scratch/tin/R_pkg/'

	#:fi

	#--export SIF=/global/home/users/tin-bofh/singularity-repo/perf_tools_latest.sif # see CF_BK/sw/sa_tool.rst
	export SIF=/global/home/groups/scs/tin/singularity-repo/perf_tools_latest.sif  # brc 2021.09
	export OMPI_MCA_orte_keep_fqdn_hostnames=t

	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_hpcs_module"
} # end add_hpcs_module 

##-----------------------------

#### pulled from add_hpcs_module, may need to have that loaded before loading this.
add_hpl_staging_module () {

	# 2025.1006 EL8
	module load  gcc/13.2.0  openmpi/4.1.6 hpl

	    	#:if [[ -d /global/software/sl-7.x86_64/modules/intel ]] ; then 
			#module load intel openmpi mkl
			#module load intel/2016.4.072 mkl/2016.4.072 openmpi/2.0.2-intel # n0300sav2 1080ti staging test
			#:module load  intel/2018.1.163 mkl/2018.1.163 openmpi/2.0.2-intel # lr6/savio3 # ~1600 GFlop/s
			#++ 2020.11: module load   intel/2019.4.0.par # trying for cm2/amd, should have intelmpi and mkl in it
			### below path for Intel Parallel Studio XE Legacy is *might* affect hpl perf, best avoid (or maybe then dont use icc2018)  
			### turned out to be ok after all, but don't remember why i needed it, so commenting out to avoid problem
			### problem was really MKL_DEBUG_CPU_TYPE=5 and possibly OMP_NUM_THREADS=4
			#:export PATH=/global/software/sl-7.x86_64/modules/langs/intel/parallel_studio_xe_2019_update1_cluster_edition/compilers_and_libraries_2019.4.243/linux/mpi/intel64/bin/legacy:${PATH}
			#export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/global/software/sl-7.x86_64/modules/langs/intel/parallel_studio_xe_2019_update1_cluster_edition/compilers_and_libraries_2019.4.243/linux/compiler/lib/intel64_lin
			#//module load  hdf5/1.8.20-intel-p netcdf/4.6.1-intel-p 
			#//brc has different version number for hdf5... not needed there... 

		    #module load intel/2016.4.072 mkl/2016.4.072 openmpi/2.0.2-intel # 2016 is still module's default for now (works for knl)
			#module load intel/2018.1.163 mkl openmpi
			#:export PATH=~tin/HPCS_toolkit/benchmark/staging_sl7:${PATH} # mpi_nxnlatbw
 	    	#:fi

	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_hpl_staging_module"
} # end add_hpl_staging_module 

##-----------------------------

## place holder, ponder having this to 
## module load different set of env for hpl testing
## but module load  intel/2018.1.163 mkl/2018.1.163 openmpi/2.0.2-intel 
## is the one that works well for past couple of years. -2021.05
add_alt_hpl_staging_module () {
			echo "not currently implemented L299"  >&2
			echo "a compact simple .bashrc maybe best for consistent benchmark"  >&2
			#++ 2020.11: module load   intel/2019.4.0.par # trying for cm2/amd, should have intelmpi and mkl in it

} # end add_alt_hpl_staging_module 

##-----------------------------

## these were temporary used trying to run hpl on AMD Epyc Rome
## using OpenMP + MPI
## never got them to perform well either
## and these settings are detrimental to to traditional MPI only HPL 
## eg n0201sav3 went from 1520 to 1102 GFlop/s 
## NOT currently used as of 2021.0521
## change name as desired
add_env4omp() {
	# below should allow use of n0001 (and fqdn will add .cm2 to mpi ssh)
	# but maybe cause of bad HPL performance (eg n0201sav3 drop from 1520 to 1102 GFlop/s)
	export MKL_DEBUG_CPU_TYPE=5
	#export HPL_LOG=2
	#export I_MPI_DEBUG=4
	#export OMP_DISPLAY_ENV=verbose
	export OMP_NUM_THREADS=4
	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_env4omp"
} # end add_env4omp

##-----------------------------

add_hpcs_bin () {
	##--echo "Path before mocking: $PATH"
	#AddtoString PATH /global/home/users/tin-bofh/rhel7/
	AddtoString PATH /global/home/groups/scs/IB-tools 
	AddtoString PATH /global/home/groups/scs/tin
	AddtoString PATH /global/home/groups/scs/tin/rhel7
	#AddtoString PATH /global/scratch/tin/meli           # osu_*
	AddtoString PATH /global/home/groups/scs/meli/      # osu_*
	AddtoString PATH /global/home/groups/scs/yqin		# stream
	##--echo "Path after mocking: $PATH"
	COMMON_ENV_TRACE="$COMMON_ENV_TRACE add_group_bin_ends"

	AddtoString PATH /global/scratch/tin/singularity-repo  # cvs via container
} # end add_hpcs_bin 

##-----------------------------

add_path_that_exist () {
	# "common", run everywhere
	# AddToString should check that the path exist on a given host anyway

	AddtoString PATH /home/tin/tin-gh/abricate/bin
	#if [[ -d /home/tin/tin-gh/abricate/bin ]]; then
			#export PATH=$PATH:/home/tin/tin-gh/abricate/bin/
	#fi

} # end add_path_that_exist

##-----------------------------

###
### OLD MPI stuff
###
set_old_mpi_env () {

	export OMPI_MCA_orte_keep_fqdn_hostnames=t

	COMMON_ENV_TRACE="$COMMON_ENV_TRACE set_OLD_MPI_env"
	export COMMON_ENV_TRACE

	# all have been commented out before moving into a fn here
	# just freeing up "main()" to make it slimmer
	#module purge
	#module load osu_benchmark/5.3  # sl7 only?
	# enable these for ucx statck (by Wei ~2023.07)
	#module purge
	##module load osu_benchmark/5.3
	#module load  gcc/11.3.0   openmpi/5.0.0-ucx   osu_benchmark/5.3

	# cf1 64core hpl... did not work in amd epyc
	#module purge
	#module load intel/2016.4.072 openmpi/2.0.2-intel mkl/2016.4.072  ##
	#export PATH=~tin/gsHPCS_toolkit/benchmark/hpl/hpl-2.2/bin/intel64_phi_7210/:$PATH       # intel 2016 compiler stack

	####
	#### host and/or situation specific setup should go to block higher up
	#### here for some last minute, temp stuff
	####

	# should really test for cluster, but not easy... 
	# if [[ ${MAQUINA} != bofh ]]; then
	#:if [[ -f  /global/software/sl-7.x86_64/modfiles/tools/osu_benchmark/5.3 ]]; then 
	#:	module purge
	#:	module load osu_benchmark/5.3
	#:fi

} # end set_old_mpi_env () 

##-----------------------------

###
### Perl stuff
###
set_perl_env () {

	#echo "perl env settings"  > /dev/null
	export DBG_PERL_env_settings_fn=L500
    COMMON_ENV_TRACE="$COMMON_ENV_TRACE set_perl_env"

	if [[ -d /home/tin/perl5 ]]; then
		PATH="/home/tin/perl5/bin:${PATH:+:${PATH}}"; export PATH;
		# don't remember what this is for and where...
		#PERL5LIB="/home/tin/perl5/lib/perl5${PERL5LIB:+:${PERL5LIB}}"; export PERL5LIB;
		PERL5LIB="/home/tin/perl5/lib/perl5:${PERL5LIB:+:${PERL5LIB}}"; export PERL5LIB;
		#PERL_LOCAL_LIB_ROOT="/home/tin/perl5${PERL_LOCAL_LIB_ROOT:+:${PERL_LOCAL_LIB_ROOT}}"; export PERL_LOCAL_LIB_ROOT;
		PERL_LOCAL_LIB_ROOT="/home/tin/perl5:${PERL_LOCAL_LIB_ROOT:+:${PERL_LOCAL_LIB_ROOT}}"; export PERL_LOCAL_LIB_ROOT;
		PERL_MB_OPT="--install_base \"/home/tin/perl5\""; export PERL_MB_OPT;
		PERL_MM_OPT="INSTALL_BASE=/home/tin/perl5"; export PERL_MM_OPT;
	fi

	if [[ -d /global/home/users/tin/perl5/bin ]]  ; then
		# perl Expect CPAN 2025.03.17
		#PATH="/global/home/users/tin/perl5/bin${PATH:+:${PATH}}"; export PATH;
		PATH="/global/home/users/tin/perl5/bin:${PATH:+:${PATH}}"; export PATH;
		#PERL5LIB="/global/home/users/tin/perl5/lib/perl5${PERL5LIB:+:${PERL5LIB}}"; export PERL5LIB;
		PERL5LIB="/global/home/users/tin/perl5/lib/perl5:${PERL5LIB:+:${PERL5LIB}}"; export PERL5LIB;
		PERL_LOCAL_LIB_ROOT="/global/home/users/tin/perl5:${PERL_LOCAL_LIB_ROOT:+:${PERL_LOCAL_LIB_ROOT}}"; export PERL_LOCAL_LIB_ROOT;
		PERL_MB_OPT="--install_base \"/global/home/users/tin/perl5\""; export PERL_MB_OPT;
		PERL_MM_OPT="INSTALL_BASE=/global/home/users/tin/perl5"; export PERL_MM_OPT;

	fi

} # set_perl_env () end


################################################################################
### define alias
### ----------------------------------------------------------------------------
### originally from from .alias, 
### merging into here cuz want to be lazy and just link .bashrc for ~ to github
################################################################################
defineAlias () {

	alias whatsMyIp='curl https://ipinfo.io/ip'
	alias whatsMyIp2='curl ifconfig.me'         #  also https://checkip.amazonaws.com/    ip4.me is good as web page
	alias reboot='echo R U sure U want to do that?'
	alias fecha="date +%Y%m%d.%H%M.%S" # format Year.mmdd.HourMinute.Sec # %s is sec since 1970-0101
	alias ls0="ls  -l | perl -lane 'if ($F[4] == 0 )    { print \$_ };' "   # can use $_ in shell, but need \$_ for sourced script
	alias ls-0="ls -l | perl -lane 'if ($F[4] != 0 )    { print \$_ };' "
	#alias ls-0="/home/hoti1/applet/script/ls-0.pl"
	#alias ls0="/home/hoti1/applet/script/ls0.pl"

	alias listuid="ypcat passwd | awk -F: ' {print \$3 \" \" \$1} ' | sort -n"
	alias listgid="ypcat group  | awk -F: ' {print \$3 \" \" \$1} ' | sort -n"

	#alias Dirs='dirs | sed "s/\ /\n/g"'  	# don't work in bash 3.2.57 x86_64-apple-darwin17
	alias Dirs="dirs | tr ' ' '\n'"		# work in macos # better to use dirs -v now
	alias printDbg='env | egrep DBG\|ENV_TRACE\|DOT\|SKEL\|SOFT'
	alias printTrace='env | fgrep ENV_TRACE | sed "s/ /\n/g"'
	alias printPath='echo $PATH | sed "s/:/\n/g"'
	alias printLib='echo $LD_LIBRARY_PATH | sed "s/:/\n/g"'
	alias printMod='echo $MODULEPATH | sed "s/:/\n/g"'
	alias printPerl5Lib='echo $PERL5LIB | sed "s/:/\n/g"'
	alias chrome=chromium-browser 
	alias hilite="grep --color -C100000"   # eg ip a | hilite inet
	alias xt="lxterminal"	# mostly in wsl 
	alias xlock="gnome-screensaver-command -l"	# lock screen and prompt for password right away.
	alias xlck="gnome-screensaver-command -l"	# lock screen and prompt for password right away.
	alias xlk="gnome-screensaver-command -l"	# lock screen and prompt for password right away.
	alias shot="mate-screenshot -i"	# Zorin
	#alias psh="ps H -H -eF -jl --context --headers --forest"
	# overwrite default behaviour, keep command name
	#alias ssh='ssh -o StrictHostKeyChecking=no' # already done by some default cluster cf
	alias ssh="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2"
	alias lrc1="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 128.3.7.151" # login node 1  (till .154)
	alias lrc2="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 128.3.7.152" # login node 2
	alias lrc3="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 128.3.7.153" # login node 3
	alias lrc4="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 128.3.7.154" # login node 4
	alias xfr1="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 -o StrictHostKeyChecking=no lrc-xfer.lbl.gov" # globus dtn scp
	alias viz1="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 -o StrictHostKeyChecking=no lrc-viz.lbl.gov"  # realvnc
	alias asbl="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 scg-ansible"
	alias scm="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 scs-cm"
	alias brc="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 brc.berkeley.edu" # login node 1
	alias brc0="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 ln000.brc.berkeley.edu" # login node 0, reactivated 2026.06, formerly n0060.sav4
	alias brc1="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 ln001.brc.berkeley.edu" # login node 1.  my preferred, so i don't have to think if there was a node 0
	alias brc2="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 ln002.brc.berkeley.edu" # 
	alias brc3="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 ln003.brc.berkeley.edu" #
	alias dtn="ssh -Y -o ServerAliveInterval=300 -o ServerAliveCountMax=2 -o StrictHostKeyChecking=no dtn.brc.berkeley.edu" # globus xfer scp
	alias sshfs="sshfs -o ServerAliveInterval=300 -o ServerAliveCountMax=2"  # tin@dtn.brc.berkeley.edu:/global/scratch/users/tin  ~/mnt/brc-gs
	alias sshfs_brc0="sshfs -o ServerAliveInterval=300 -o ServerAliveCountMax=2  tin@dtn.brc.berkeley.edu:  ~/mnt/brc0"
	alias sshfs_brc="sshfs -o ServerAliveInterval=300 -o ServerAliveCountMax=2  tin@dtn.brc.berkeley.edu:/global/scratch/users/tin  ~/mnt/brc-gs"
	alias sshfs_lrc="sshfs -o ServerAliveInterval=300 -o ServerAliveCountMax=2      tin@lrc-xfer.lbl.gov:/global/scratch/users/tin  ~/mnt/lrc-gs"
	alias sshfs_bofh="sshfs -o ServerAliveInterval=300 -o ServerAliveCountMax=2  tin@bofh.lbl.gov:/  ~/mnt/bofh"
	alias PS="ps -eLFjlZ  --headers "
	alias axms="ps axms"	# threads view with lots of hex
	alias aux="ps auxf"	# f for ascii forest
	alias psr="ps -ALo pid,ppid,pcpu,wchan:16,psr,cmd:90,user --header | grep --color -C 200 PID.*USER"	# processor core number of ea pid
	# vncserver -depth def 24, 8, 15, 16 can be used, anything else could crash.  32 apparently was a bad number to use!
	alias vncsvr12='vncserver -geometry 1280x800 -depth 16'   #  macbook full screen, native 2304x1440. said should scale to 1400 x 900 but did not find it to be doing that.
	alias vncsvr14='vncserver -geometry 1440x840 -depth 24'   #  macbook pro window, native 2880x1800 Retina.  y=860 causes gvncviewer to scroll, so not using

	alias vncsvr16='vncserver -geometry 1540x760 -depth 24'    #  1600x900  m42
	alias vncsvr19='vncserver -geometry 1810x1010 -depth 24'   #  1920x1080 display mca
	alias vncsvr24='vncserver -geometry 2400x1420 -depth 24'   # actual 2560x1600
	#alias vncsvr4k='vncserver -geometry 3700x2040 -depth 24'   # 4k res 3840x2160
	alias vncsvr4k='vncserver-virtual -geometry 3810x2064 -depth 24'   # 4k res 3840x2160, works well in win11
	alias vncsvrTl='vncserver -geometry  900x1060 -depth 24'   # tall and narrowish window for single browser window
	#alias rdp1='rdesktop -N -a 16 -g 1840x1000'


	alias rpmf="rpm -qa --qf '%{NAME} \t\t %{VERSION} \t %{RELEASE} \t %{ARCH}\n'"

	# luster hax0r
	alias lfs_ost_fix="lfs setstripe -c -1 ." # -1 means to use all ost, rather than kept to single one, which might be out of space #lustre

	#alias sin=/usr/local/bin/singularity
	#alias Git=~/app/bin/git
	alias nxc=/usr/NX/bin/nxclient
	# lazy finger alias
	alias ef='ps -ef'
	alias lt="ls -latr"
	alias ltr="ls -latr"
	#alias sq="squeue"          ##slurm
	alias squ="squeue"          ##slurm
	alias sqt="squeue -u tin"  ##slurm
	alias assoc="sacctmgr show associations -p"                    ##slurm
	alias sevents="sacctmgr show events start=2020-01-01T00:00"    # node=n0270.mako0 # history of sinfo events (added by scontrol) ##slurm

    alias sinfo-N='sinfo --Node --format "%14P %N %.8t %E"' # better sinfo --Node; incl idle  ##slurm partition name first (though subject to repeat), then node
    #//alias sinfo-N='sinfo --Node --format "%N %14P %.8t %E"' # better sinfo --Node; incl idle  ##slurm
    # -N is node centric, ie one node per line, has to be first arg
    # -p PARTNAME  # can add this after aliased command instead of using grep for specific queue
	alias sinfo-f='sinfo --Node --format "%N %.8t %16E %f"' # Node centric info, with slurm feature 


    alias sinfo-R='sinfo -R -S %E --format="%9u %19H %6t %N %E"'   # -Sorted by rEason (oper input reason=...) ##slurm
    # %E is comment/reason, unrestricted in length.  
    # once -R is used, it preced -N, but this output is good for sorting by symptoms
	export SACCT_FORMAT="JobID%20,JobName,User,Partition,NodeList,Elapsed,State,ExitCode,MaxRSS,MaxVMSize,AllocTRES%32"  # better def output for sacct -j ref: https://docs.ycrc.yale.edu/clusters-at-yale/job-scheduling/resource-usage/



	alias grep='grep --color=auto'
	#alias vi=vim	# vim not avail on sl7
	#alias vim="\vim -c 'set shiftwidth=2 tabstop=4 formatoptions-=cro list'" 		# hopefully tab remains as tab for normal file edit
	alias vit="\vim -c 'set shiftwidth=4 tabstop=4 formatoptions-=cro list nu noexpandtab paste'"    # syntax=yaml is what's expected.  syntax=on disables it.  -= does the trick.  
	alias vis="\vim -c 'set shiftwidth=2 tabstop=4 formatoptions-=cro list nu expandtab  modelines=1 paste'"    # for python coding.  ansible yaml may need tabstop=2
	#alias vis="\vim -c 'set shiftwidth=2 tabstop=4 expandtab syntax'"    # for python coding.  ansible yaml may need tabstop=2
	alias vig="\vim -c 'set shiftwidth=2 tabstop=2 formatoptions-=cro list nu showcmd showmode autoindent smartindent smarttab noerrorbells visualbell hlsearch showmatch cursorline'" # filetype=on'" # geerlingguy .vimrc
  ## syntax still not automatic on in mac... test in linux...
  ##filetype indent # not sure how to set this option as cli arg
	alias gvim="gvim -c 'set shiftwidth=2 tabstop=4 formatoptions-=cro list'" 		
	alias gvis="gvim -c 'set shiftwidth=2 tabstop=4 formatoptions-=cro list nu expandtab'"  
	alias lynx=elinks
	alias lsRotational='ls -l /sys/block/*/queue/rotational'
	alias catRotational='cat /sys/block/*/queue/rotational'
	alias sanePaste='printf "\e[?2004l"'  # ie disable bracketed paste mode, do this before invoking tmux

	###
	### epiinfo, mostly brc
	###
 	alias paup=/global/scratch/users/tin/cacheDir/image2/paup4.sif
	#alias paup="singularity exec /global/scratch/users/tin/cacheDir/image2/paup4.sif paup4"

	###
	### stuff for ETA/CMAQ
	###
	alias  Monitor='watch -d -n 30 "squeue -u tin --start | grep -v JOBID ; squeue -u tin --long | egrep -v 2019\|JOBID; echo "" ; pwd; wc iolog_000.out ; ls -ltr *nc iolog_000.out; echo ""; grep Walltime iolog_000.out | tac  "'
	alias MonitorX='watch -d -n 30 "echo ""; squeue -u tin --format="%.18i %.9P %.8j %.8u %.2t  %.19S %.6D %20Y %R", --sort=S ; echo "" ; wc iolog_000.out ; ls -ltr *nc iolog_000.out; echo ""; grep Walltime iolog_000.out | tac "' # somehow don't work as alias inside watch, maybe quotes problem, which somehow watch managed to manage nested "" 

	###
	### Alias that need to be defined as function
	### use declare -F to list defined functions
	### use declare -f to see all gory details
	### NOTE: fn must end with ; before closing with }
	###

	Size() { ls -l $* | awk '{sum+=$5} END {print sum}' ; }         # Size *.txt  # not /usr/bin/size!

	##slurm alias, experimenting...
	Sinfo() { sinfo  | awk '{print $1 "  " $2 "  " $3 "  " $4}' | sort -u ; }
	COMMON_ENV_TRACE="$COMMON_ENV_TRACE defineAlias_end"

} # end defineAlias

##-----------------------------

###
### mac alias, future may have to add more mac specific stuff ??
###
defineAliasMac () {
	hostIsMac=$(uname -a | grep -c Darwin)
	if [[ $hostIsMac -eq 1 ]]; then
		[[ -f /Applications/RealVNC/VNC\ Viewer.app/Contents/MacOS/vncviewer ]] && alias vncviewer='/Applications/RealVNC/VNC\ Viewer.app/Contents/MacOS/vncviewer' 
		[[ -f /Applications/x2goclient.app/Contents/MacOS/x2goclient ]] && alias x2go=/Applications/x2goclient.app/Contents/MacOS/x2goclient
		# not sure why, but mac don't seems to heed the defineAlias block above, so explicitly re-define these.
		#alias vim="vim -c 'set shiftwidth=2 tabstop=4 formatoptions-=cro'"   # ansible yaml may need tabstop=2 :(
		#alias vim="vim -c 'set syntax=on shiftwidth=2 tabstop=4 formatoptions-=cro'"   # ansible yaml may need tabstop=2 :(
		COMMON_ENV_TRACE="$COMMON_ENV_TRACE macStuff"
	fi

} # end defineAliasMac 

##-----------------------------

###
### win alias, kludgy...
###
defineAliasWin () {
	if [[ -f '/mnt/c/Program Files/Microsoft VS Code/bin/code' ]]; then
		alias code="'/mnt/c/Program Files/Microsoft VS Code/bin/code'"
		alias vscode="echo vscode binary is named code"
	fi
} # end defineAliasWin

##-----------------------------

###
### sge alias, no longer useful
###
defineAliasSge () {
	alias qchk="qstat -f | awk '\$6 ~ /[a-zA-Z]/ {print \$0}'"
	alias qchk="qstat -f | awk '\$6 ~ /[a-zA-Z]/  &&  \$1 ~ /default.q@/  {print \$0}'"
	alias qs="qstat"
	#qstat -f | grep au$                                                             # will get most of the nodes with alarm state, but misses adu, auE...
	#qstat -f | awk '$6 ~ /[a-zA-Z]/ {print $0}'                                     # some host have error state in column 6, display only such host
	#qstat -f | awk '$6 ~ /[a-zA-Z]/  &&  $1 ~ /default.q@compute/  {print $0}'      # add an additional test for nodes in a specific queue
	alias qmon="/cm/shared/apps/sge/2011.11p1/bin/linux-x64/qmon"  #don't work anyway
	alias qstate=/home/hoja2/bin/qstatstate.py
	alias qstate2=/home/hoja2/bin/qstatstate_op.py
	alias qtop=/home/hoti1/code/git/qtop/qtop.py
	alias qtop.py=/home/hoti1/code/git/qtop/qtop.py

	qhostTot() { qhost | sed 's/G//g' | awk '/^sky/ {h+=1; c+=$3; m+=$8} END {print "host="h " core=" c " RAM=" m "G"}' ; }

} # end defineAliasSge


################################################################################
### Claude config block, https://cborg.lbl.gov/tools_claudecode/
################################################################################

defineClaude () {

# bigmac2 need: eval "$(/opt/homebrew/bin/brew shellenv bash)"
[[ -f ~/.ssh/.api ]] && source ~/.ssh/.api    # this file not in git, but 1pwd

# Set authorization and base URL
export ANTHROPIC_AUTH_TOKEN=$CBORG_API_KEY
export ANTHROPIC_BASE_URL=https://api.cborg.lbl.gov

# Model selection -- set to latest version of each model
# NOTE: You will need to update these each time a new model is released
# NOTE: Other models can be used, but ClaudeCode will incorrectly calculate API costs
export ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-4-5
export ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-4-6
export ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-4-6

# Default conversation model
export ANTHROPIC_MODEL=claude-sonnet-4-6

# Default subagent model
export CLAUDE_CODE_SUBAGENT_MODEL=claude-haiku-4-5

# Recommended setting
export DISABLE_NON_ESSENTIAL_MODEL_CALLS=1

# Recommended setting
export DISABLE_TELEMETRY=1

# Recommended setting for compatibility
export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1

# Recommended setting to reduce model throttling
# Higher max output tokens can be used but may cause prompts to be rejected with "too many tokens" error
export CLAUDE_CODE_MAX_OUTPUT_TOKENS=8192

COMMON_ENV_TRACE="$COMMON_ENV_TRACE personal_bashrc_ClaudeFash"

} # end defineClaude

################################################################################
# this fn setup claude to use Gemine Flash backend, cheaper, we have Google plan for 2026

defineClaudeFlash () {

# bigmac2 need: eval "$(/opt/homebrew/bin/brew shellenv bash)"
[[ -f ~/.ssh/.api ]] && source ~/.ssh/.api    # this file not in git, but 1pwd


# cborg track by IP, VPN or explicitly go to API to allow it
# but bigmac2 resulted in ipv6 being allowed
# but claude seems to be using ipv4, so trying to set this:
export NODE_OPTIONS="--dns-result-order=ipv6first"
# then run claude, but still complain IPv4 not authorized
# https://test-ipv6.com/ show ipv6 100% pass.  need vpn?  need way to allow v4?


# Set authorization and base URL
export ANTHROPIC_AUTH_TOKEN=$CBORG_API_KEY
export ANTHROPIC_BASE_URL=https://api.cborg.lbl.gov


# Model selection -- using aliases to latest version of each model
export ANTHROPIC_DEFAULT_HAIKU_MODEL=gemini-flash-lite
export ANTHROPIC_DEFAULT_SONNET_MODEL=gemini-flash
export ANTHROPIC_DEFAULT_OPUS_MODEL=gemini-flash-high

# Default conversation model
export ANTHROPIC_MODEL=gemini-flash

# Default subagent model
export CLAUDE_CODE_SUBAGENT_MODEL=gemini-flash-lite

# Recommended setting
export DISABLE_NON_ESSENTIAL_MODEL_CALLS=1

# Recommended setting
export DISABLE_TELEMETRY=1

# Recommended setting for compatibility
export CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1

# Recommended setting to reduce model throttling
# Higher max output tokens can be used but may cause prompts to be rejected with "too many tokens" error
export CLAUDE_CODE_MAX_OUTPUT_TOKENS=8192

COMMON_ENV_TRACE="$COMMON_ENV_TRACE personal_bashrc_ClaudeFash"

} # end defineClaudeFlash



################################################################################
################################################################################
### "main" - script start point
################################################################################
################################################################################

umask 0002      # i do want file default group writable

# https://sylabs.io/guides/3.5/user-guide/appendix.html
#// export cacheDir=/tmp  # keep it undefined if no need to redirecto to scratch in non quota controller env
[[ -d /global/scratch/tin/cacheDir       ]] && export cacheDir=/global/scratch/users/cacheDir
[[ -d /global/scratch/users/tin/cacheDir ]] && export cacheDir=/global/scratch/users/tin/cacheDir
#?? testing for scratch hangs login when scratch not avail :-\   not, at least not when scratch is outright not avail, maybe only when scratch is hanging?
[[ -d /local/users/tin/cacheDir ]]          && export cacheDir=/local/users/tin/cacheDir
[[ -d $cacheDir ]] && export SINGULARITY_CACHEDIR=$cacheDir
[[ -d $cacheDir ]] && export SINGULARITY_TMPDIR=$cacheDir
[[ -d $cacheDir ]] && export SINGULARITY_WORKDIR=$cacheDir
[[ -d $cacheDir ]] && export APPTAINER_TMPDIR=$cacheDir     # else apptainer will make noise now
[[ -d $cacheDir ]] && export APPTAINER_WORKDIR=$cacheDir


# the following will not save .bash_history when exit bash, so no xfer b/w sessions
# very useful when putting pw in env var 
export ANSIBLE_NOCOWS=1
export HISTFILESIZE=100
export HISTTIMEFORMAT="%d/%m/%y %T "	# once enabled, .bash_history get timestamp data as comment before each cmd.  eg #1504106987

#echo "DBG Path before source modules.sh.  $PATH"
[[ -f /etc/profile.d/modules.sh ]] && source /etc/profile.d/modules.sh
#echo "DBG Path after source modules.sh.  $PATH"
export EDITOR=vi
#set -o vi     # allow ESC, /string ENTER for searching command line history.
# nah, better to use ^R to search bash history


# my bashrc somehow doesn't get the right module (lua, which still depends on tcl!)
# which module should be an alias of 28 lines (not 4)
# doing this at the end should fix this.  if not, source it from the shell.
[[ -f /etc/bashrc ]] && source /etc/bashrc 	# this was in Line 122 also.

[[ -f ~/.bash_profile ]] && source ~/.bash_profile 	# brew install for claude on bigmac2 used profile (may indeed not want to source every time)

###=====================================================================###
###=====================================================================###
### .bashrc has degraded to long code chunk in "main" 
###   if rewrite, maybe put much of code below into task specific fn
###   that host/group can run or not... 
###   + check the conda fns below too.
###=====================================================================###
###=====================================================================###

################################################################################
### main calling fn
##### invoking fn()'s
################################################################################


add_brc_module 		# CGRL/vector SMF
add_local_module	# runnable in c7, cueball, likely other, without presenting much problem hopefully
### hpcs stuff - may want to add check before calling fn, but okay too just let function do basic check
add_hpcs_bin
add_hpcs_module  	# overwrite PATH and don't export it back correctly??  only in SL6... ??  but overall works well for lrc 2019.08
add_path_that_exist # blunt check for dir, if exist, add path (ie run on all host)
add_personal_module 
set_old_mpi_env 
set_maquina_env		# check for hostname and set machine specific settings, mostly various old laptop/VM

if [[ -f ~/.FLAG_cmaq_test_yes ]]; then
	add_cmaq_module	#> modules from pghuy, needed to run Ling's cmaq  # tried to code it into sbatch script now, but issues.  safest to have it here in .bashrc
elif [[ -f ~/.FLAG_hpl_staging_test_yes ]]; then
	# staging env for hpl maybe the default if not running cmaq env.... tbd
	#-- echo "module load stuff for run_staging_test script requiment here"
	add_hpl_staging_module
fi 


# these should not be needed unless in interactive shell
if [[ $- == *i* ]]; then
	setPrompt     # rocky 8 /etc/bashrc has  PS1 setting but the screen/vte vm stuff isn't working for me, might need more surgery... postpone for another time
	defineAlias
	defineAliasMac
	defineAliasWin 
	#defineClaude
	defineClaudeFlash
	#defineAliasSge
	[[ -f ~/.bashrc_cygwin ]] && source ~/.bashrc_cygwin && COMMON_ENV_TRACE="$COMMON_ENV_TRACE bashrc_cygwin"
	##[[ -f ~/.alias_bashrc  ]] && source ~/.alias_bashrc  && COMMON_ENV_TRACE="$COMMON_ENV_TRACE alias_bashrc"  # using .bash_alias, sourced by .bashrc_cygwin
fi

########################################

COMMON_ENV_TRACE="$COMMON_ENV_TRACE personal_bashrc_end"
export COMMON_ENV_TRACE


################################################################################
################################################################################
################################################################################




########################################


# seems like this bracked paste feature is also adding space to end of line and incorrectly joining lines, 
# which make pasting indented line a real PITA
# so forcing a disable everywhere and see if it help.  (there was alias defined above, sanePaste)
# force disable bracketed paste, most annoying in vim, which this still doesn't help.
# alias sanePaste doesn't help either :-\
printf "\e[?2004l"
stty sane
#reset



# homebrew, on weasel/wsl and bofh24.  might need to add extra check that it is present... ++
# not really useful in weasel, as k9s also launch firefox bin from wsl and can't get work out the security device thing/MFA/Passkey hurdle.
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"


################################################################################
# vim modeline, also see alias `vit`
# vim:  noexpandtab nosmarttab noautoindent nosmartindent tabstop=4 shiftwidth=4 paste formatoptions-=cro 

