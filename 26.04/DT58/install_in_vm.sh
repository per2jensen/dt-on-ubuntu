#!/bin/bash

##
## Author: Per Jensen
## Contact: per2jensen@gmail.com
## Licensed under the Apache License 2.0
##

# This script by default run the script to install a released version of darktable
#
# use the "-m" option to compile darktable master instead in the VM

source envvars


# check if VM exists and is running
multipass list |grep -P "${VM_NAME}\s"
if [ $? == "0" ]
then
    multipass info ${VM_NAME} |grep -E  "State.*?Running"
    if [ $? != "0" ]
    then
        multipass start ${VM_NAME}
    fi
    multipass info ${VM_NAME} |grep -E  "State.*?Running"
    if [ $? != "0" ]
    then
        echo "VM: ${VM_NAME}" does not start, exiting
        exit 1 
    fi
else
    # create the VM
    multipass launch -n ${VM_NAME} -d ${VM_SIZE} ${VM_IMAGE}
    if [ $? != "0" ]
    then
        echo "VM: ${VM_NAME}" does not start, exiting
        exit 1     
    fi
fi

echo execute script: \"${DT_COMPILE_SCRIPT}\" in virtual machine ${VM_NAME}
echo update OS and start compiling Darktable in virtual machine ${VM_NAME}
multipass transfer ${DT_COMPILE_SCRIPT} ${_COMPILE} envvars ${VM_NAME}:
multipass exec ${VM_NAME}  -- chmod u+x ${DT_COMPILE_SCRIPT} ${_COMPILE}
# in VM: install dependencies, compile and install, then print DT's --version info
multipass exec ${VM_NAME} -- ./${DT_COMPILE_SCRIPT}
