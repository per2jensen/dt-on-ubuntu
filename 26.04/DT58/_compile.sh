#!/bin/bash -x

set -euo pipefail

source envvars

#########################
# don't change below
#########################
echo user compiling: 
id

# install loads of dependencies
#
# Use Ubuntu 26.04 (Resolute) LLVM/Clang packages.
# No external apt.llvm.org repository is required.
sudo apt update && sudo apt upgrade -y

sudo apt install -y \
   llvm-21 llvm-21-dev llvm-21-runtime \
   clang-21 \
   lld-21 \
   libclang-21-dev libclang1-21 libclang-common-21-dev \
   libomp-21-dev libomp5 \
   opencl-c-headers opencl-headers \
   nvidia-opencl-dev ocl-icd-opencl-dev \
   intltool cmake

if [ $? != "0" ]
then
    echo "1: Package installation failed, exiting"  && exit
fi 

sudo apt install -y  libxml2-utils xsltproc libsaxon-java libpthreadpool0 libpthreadpool-dev  \
   libc6-dev libglib2.0-dev   \
   liblensfun-dev liblensfun-bin libcurl4-openssl-dev libjpeg8-dev libtiff-dev liblcms2-dev libjson-glib-dev  \
   libgtk-3-0 libgtk-3-dev libxml2-dev libxml2-16 librsvg2-2 librsvg2-dev libsqlite3-dev  \
   libexiv2-dev libpugixml-dev lua5.4 liblua5.4-0 liblua5.4-dev libgphoto2-6 libgphoto2-dev colord libcolord-dev  \
   libgraphicsmagick1-dev imagemagick libmagick++-7.q16-dev libopenexr-dev libopenexr-3-1-30 desktop-file-utils \
   libgmic-dev libopencv-dev libopencv-core-dev libopencv-imgproc-dev libopencv-highgui-dev libopencv-videoio-dev libopencv-features2d-dev

if [ $? != "0" ]
then
    echo "2: Package installation failed, exiting"  && exit
fi 

sudo apt install -y  libflickcurl-dev libraptor2-dev libopenjp2-7-dev libopenjp2-7 libopenjp2-tools libosmgpsmap-1.0-dev libosmgpsmap-1.0-1  \
   libcolord-gtk-dev libcolord-gtk1 libcups2-dev libcups2  \
   libavif-bin libavif-dev libavif-gdk-pixbuf  \
   libsecret-1-dev libsecret-1-0   \
   libimage-exiftool-perl libonnxruntime-dev onnxruntime-tools libonnxruntime1.23

if [ $? != "0" ]
then
    echo "3: Package installation failed, exiting"  && exit
fi 

sudo apt install -y  dh-make debhelper libheif-dev libportmidi-dev libsdl2-dev potrace libpotrace-dev libarchive-dev

if [ $? != "0" ]
then
    echo "4: Package installation failed, exiting"  && exit
fi 

# update lensfun db, 
# https://discuss.pixls.us/t/darktable-4-2-lens-correction-finds-my-lens-but-not-camera/34990
#lensfun-update-data  || echo "lensfun-update-data failed, continuing anyway"

mkdir -p "$DT_SRC_FOLDER"

if [[ ! -e "$DT_SRC_FOLDER/.git"  ]]; then
    git clone https://github.com/darktable-org/darktable.git "$DT_SRC_FOLDER" 2>&1|tee -a "$LOG" 
    if [[ "${PIPESTATUS[0]}" != "0" ]]; then
        echo \"git clone\" failed, exiting
        exit 1
    fi
fi

cd "$DT_SRC_FOLDER"
git pull
git checkout "${RELEASE}" 2>&1|tee -a "$LOG"

if [[ "${RELEASE}"  == "master" ]]; then
   echo "git pull --ff-only about to be run" | tee -a "$LOG"	
   git pull --ff-only
fi


# see here: https://github.blog/2022-04-12-git-security-vulnerability-announced/
# if installing outside $HOME, prefix next line with sudo
#git config --global --add safe.directory "${DT_SRC_FOLDER}"


if [[ -f "$LOG" ]]; then
    rm -f "$LOG"
fi
echo "Start configuring DT...." >> "$LOG"
date >> "$LOG"
echo "INSTALL_PREFIX:  $INSTALL_PREFIX" >> "$LOG"
echo "." >> "$LOG"


if [[ -d "$DT_SRC_FOLDER/build" ]]; then
    echo "Removing old build folder..." >> "$LOG"
    rm -fr "$DT_SRC_FOLDER/build"
fi

git submodule init   2>&1|tee -a "$LOG"
if [[ "${PIPESTATUS[0]}" != "0" ]]; then
  echo \"git submodule init\" failed, exiting
  exit 1
fi

git submodule update 2>&1|tee -a "$LOG"
if [[ "${PIPESTATUS[0]}" != "0" ]]; then
  echo \"git sumodule update\" failed, exiting
  exit 1
fi

# build darktable
rm -fr "${INSTALL_PREFIX}"
./build.sh --prefix "${INSTALL_PREFIX}" --enable-ai 2>&1|tee -a "$LOG"
if [ "${PIPESTATUS[0]}" != "0" ]
then
    echo "Build failed, exiting"  && exit
fi

    
#install darktable
if [[ -d "$INSTALL_PREFIX" ]]; then
    echo "Removing old install folder..." >> "$LOG"
    rm -fr "$INSTALL_PREFIX"
fi

# if installing outside $HOME, prefix next line with sudo
cmake --build "$DT_SRC_FOLDER/build" --target install -- -j1  2>&1 |tee -a "$LOG"
if [ "${PIPESTATUS[0]}" != "0" ]
then
    echo "Installation failed, exiting"  && exit
fi

# print --version info
"${INSTALL_PREFIX}/bin/darktable" --version  2>&1|tee -a "$LOG"


if [[ -d "$DT_SRC_FOLDER/build" ]]; then
    echo "Removing build folder..." >> "$LOG"
    rm -fr "$DT_SRC_FOLDER/build"
fi

