#!/usr/bin/env bash

#
# This file is distributed under the Apache License v2.0. See LICENSE for details.
#

set -e

SCRIPT_PATH="$( cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"
platform=""

task_print_usage() {
    echo "Usage: generate_deps.sh -p [platform]"
    echo "Example: generate_deps.sh -p xcode"
    echo ""
    echo ""
    echo "------------------------------------------------------------------------------"
    echo "Platform:"
    echo "  choose a platform with -p | --platform <target>"
    echo "      ndk                   Build deps for ndk environment"
    echo ""
    echo ""
}

generate_deps() {
    # Generate dependencies per platform
    echo "Generate DEPS folder for platform $platform"
    rm -rf tmp && mkdir tmp
    cd tmp
    mkdir omvll-deps
    # Generate common elements
    ${SCRIPT_PATH}/common/compile_cpython315.sh
    ${SCRIPT_PATH}/common/compile_pybind11.sh
    ${SCRIPT_PATH}/common/compile_spdlog.sh
    if [ "$platform" == "ndk" ]; then
        ${SCRIPT_PATH}/ndk/compile_llvm_r29d.sh
        # Generate tar. The name is what ndk_r29_compile.sh looks for and what
        # the bundle is published under, so it carries the release version.
        mv omvll-deps omvll-1.12.0-linux-deps
        tar -cvf ../omvll-1.12.0-linux-deps.tar omvll-1.12.0-linux-deps
    fi
    cd ..
    rm -rf tmp
}

while [[ $# -gt 0 ]]
do
key="$1"

case $key in
    -h | --help )   task_print_usage
                    exit 0
                    ;;
    -p | --platform )
                    case $2 in
                        ndk ) if [ "$platform" != "" ]; then
                                  task_print_usage
                                  exit 1
                              fi
                              platform="$2"
                        ;;
                    esac
                    shift # past argument
                    shift # past value
                    ;;
    *)    # unknown option
    shift # past argument
    ;;
esac
done

if [ $platform != "ndk" ]; then
   echo "Please specify a valid --platform. For more information use --help." >&2
   exit 1
fi

generate_deps
rc=$?
exit $rc
