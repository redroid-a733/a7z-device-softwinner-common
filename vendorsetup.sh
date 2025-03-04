#
# Copyright (C) 2012 The Android Open Source Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

# This file is executed by build/envsetup.sh, and can use anything
# defined in envsetup.sh.
#
# In particular, you can add lunch options with the add_lunch_combo
# function: add_lunch_combo generic-eng

# vendorsetup.sh help
function vendor_help()
{
    echo "==========================================================================================="
    echo "Android13 vendorsetup help:"
    local info=""
    local i fun msg
    local sbfile=$(readlink -f ${BASH_SOURCE[0]})
    local function_pattern="^function \([a-zA-Z][a-zA-Z0-9_-]*\).*"
    for i in $(sed -n "/${function_pattern}/=" ${sbfile}); do
        fun=$(sed -n "${i}s/${function_pattern}/\1/p" ${sbfile})
        msg=$(sed -n "$((i-1))s/^\s*#\s*\(.*\)$/\1/p" ${sbfile})
        info+="`printf "  %-20s -- %s" "$fun" "$msg"`\n"
    done
    printf "$info" | sort
    echo "==========================================================================================="
}

function _vendor_env_setup()
{
    android_top_path=$(cd $(dirname ${BASH_SOURCE[0]})/../../.. && pwd)

    [ -f $android_top_path/device/softwinner/common/version.txt ] && \
    source $android_top_path/device/softwinner/common/version.txt

    if [ "$TOP_DIR" != "$android_top_path" ]; then
        unset TOP_DIR
        unset IFS
    fi

    if [ "$android_top_path" != "$ANDROID_BUILD_TOP" ]; then
        unset TARGET_PRODUCT
        unset android_device_path
        unset ANDROID_GRF_BUILD ANDROID_GRF_MERGE_PARAM
    fi

    if [ "$lichee_top_path" != "$android_top_path/longan" ]; then
        lichee_top_path=$android_top_path/longan
        lichee_build_config=$lichee_top_path/.buildconfig
    fi
    unset ANDROID_LUNCH_STAGE

    return 0
}

function _get_device_dir()
{
    if [ -z "${android_device_path}" ]; then
        echo ${android_top_path}
    else
        echo ${android_device_path}
    fi
}

# goto device dir
function cdevice()
{
    local device_dir=$(_get_device_dir)
    [ ! -d $device_dir ] && echo "Device path $device_dir not found" && return 1
    cd $device_dir
}

# goto $OUT dir
function cout()
{
    cd $OUT
}

# goto android top dir
function ca()
{
    cd $android_top_path
}

# goto common dir
function com()
{
    cd $android_top_path/device/softwinner/common
}

# goto longan dir
function cl()
{
    cd $lichee_top_path
}

function _findvalidfile()
{
    local filelist=$1
    local validlist f
    for f in $filelist; do
        [ -f $f ] && validlist+=" $f"
    done
    echo "$validlist"
}

function _loadconfig()
{
    local cfgkey=$1
    local cfgfile=$2
    local defval=$3
    local val=""
    local cfglist=$(_findvalidfile "$cfgfile")
    [ -n "$cfglist" ] && val="$(\gawk -F'=' '/^([[:space:]]*export[[:space:]]+){0,1}*'"${cfgkey}"'=/{print $2}' $cfglist | tail -n 1)"
    eval echo "${val:-"$defval"}"
}

function _soong_ui_dumpvars()
{
    local vars="$1"
    unset soong_dump_vars
    local allvals="$(cd $android_top_path && build/soong/soong_ui.bash --dumpvars-mode --vars="${vars}" 2>/dev/null)"
    [ $? -ne 0 ] && return 1

    eval "$(sed 's|^[^=]\+=||g' <<< "$allvals" | sed 's|^|soong_dump_vars+=(|;s|$|)|')"
}

# goto kernel dir
function ck()
{
    if [ -z "$(_findvalidfile "$lichee_build_config")" ]; then
        echo "Please run ./build.sh config first!"
        return 1
    fi
    local kver=$(_loadconfig LICHEE_KERN_VER "$lichee_build_config" "linux-5.4")
    cd $lichee_top_path/kernel/$kver
}

# goto longan/tools dir
function ct()
{
    cd $lichee_top_path/tools
}

# goto longan/build dir
function cb()
{
    cd $lichee_top_path/build
}

# goto longan/out/kernel/build dir
function cok()
{
    cd $lichee_top_path/out/kernel/build
}

# goto brandy dir
function cbr()
{
    local vbr=$(_loadconfig LICHEE_BRANDY_VER "$lichee_build_config")
    if [ "x$vbr" == "x1.0" ]; then
        cd $lichee_top_path/brandy/brandy-1.0/brandy
    elif [ "x$vbr" == "x2.0" ]; then
        cd $lichee_top_path/brandy/brandy-2.0/
    fi
}

# goto booloader(spl) dir
function cs()
{
    local vbr=$(_loadconfig LICHEE_BRANDY_VER "$lichee_build_config")
    if [ "x$vbr" == "x1.0" ]; then
        cd $lichee_top_path/brandy/brandy-1.0/bootloader/uboot_2014_sunxi_spl/sunxi_spl
    elif [ "x$vbr" == "x2.0" ]; then
        cd $lichee_top_path/brandy/brandy-2.0/spl
    fi
}

# goto uboot dir
function cu()
{
    local vbr=$(_loadconfig LICHEE_BRANDY_VER "$lichee_build_config")
    if [ "x$vbr" == "x1.0" ]; then
        cd $lichee_top_path/brandy/brandy-1.0/brandy/u-boot-2014.07
    elif [ "x$vbr" == "x2.0" ]; then
        cd $lichee_top_path/brandy/brandy-2.0/u-boot-2018
    fi
}

# goto longan/device/config/chips/{ic}/configs/{board} dir
function cbd()
{
    if [ -z "$(_findvalidfile "$lichee_build_config")" ]; then
        echo "Please run ./build.sh config first!"
        return 1
    fi
    local ic=$(_loadconfig LICHEE_IC "$lichee_build_config")
    local chip=$(_loadconfig LICHEE_CHIP "$lichee_build_config")
    local board=$(_loadconfig LICHEE_BOARD "$lichee_build_config")
    cd $lichee_top_path/device/config/chips/$ic/configs/$board
}

# goto longan/device/config/chips/{ic}/bin dir
function cbb()
{
    if [ -z "$(_findvalidfile "$lichee_build_config")" ]; then
        echo "Please run ./build.sh config first!"
        return 1
    fi
    local ic=$(_loadconfig LICHEE_IC "$lichee_build_config")
    local chip=$(_loadconfig LICHEE_CHIP "$lichee_build_config")
    local bussiness=$(_loadconfig LICHEE_BUSSINESS "$lichee_build_config")
    if [ "$bussiness" == "" ]; then
        cd $lichee_top_path/device/config/chips/$ic/bin
    else
        cd $lichee_top_path/device/config/chips/$ic/$bussiness/bin
    fi
}

# goto langan/bsp dir
function cbsp()
{
    [ -d $lichee_top_path/bsp ] && cd $lichee_top_path/bsp
}

# build & pack
function build()
{
    if [ -z "$TARGET_PRODUCT" ]; then
        echo "Please do lunch first!"
        return 1
    fi

    _soong_ui_dumpvars "TARGET_BOARD_IC TARGET_BOARD_KERN_VER PRODUCT_BOARD BOARD_KERNEL_ARCH"
    [ $? -ne 0 ] && return 1

    local ic="${soong_dump_vars[0]}"
    local kernel="${soong_dump_vars[1]}"
    local board="${soong_dump_vars[2]}"
    local arch="${soong_dump_vars[3]}"
    local jn=$(nproc --all)
    [ $jn -gt 8 ] && jn=$((jn/2))

    # to suport linux-x.y or x.y value config
    kernel="linux-${kernel#linux-}"
    [ -n "$arch" ] && arch="-a $arch"

    (
        cd $lichee_top_path && \
        ./build.sh autoconfig -i $ic -o android -b $board -k $kernel $arch && \
        ./build.sh distclean && \
        ./build.sh && \
        cd $android_top_path && \
        _origin_make installclean && \
        _origin_make -j $jn && \
        pack $@
    )
}

# nothing to do
function extract-bsp()
{
    echo "extract-bsp has been deprecated, no need to run it now."
    return 0
}

function _package_usage()
{
    local platform=android
    _soong_ui_dumpvars "TARGET_BOARD_CHIP PRODUCT_BOARD BOARD"

    local chip="${soong_dump_vars[0]}"
    local board="${soong_dump_vars[1]}"

    printf "Usage: pack [-cCHIP] [-pPLATFORM] [-bBOARD] [-d] [-s] [-v] [-h]
    -c CHIP (default: $chip)
    -p PLATFORM (default: $platform)
    -b BOARD (default: $board)
    -d pack firmware with debug info output to card0
    -s pack firmware with signature
    -v pack firmware with secureboot
    -h print this help message\n\n"
}

function _package()
{
    _soong_ui_dumpvars "TARGET_BOARD_IC TARGET_BOARD_CHIP PLATFORM_VERSION PRODUCT_BOARD BOARD_ADD_PACK_CONFIG"
    [ $? -ne 0 ] && return 1

    local ic="${soong_dump_vars[0]}"
    local chip="${soong_dump_vars[1]}"
    local platform_version="${soong_dump_vars[2]}"
    local board="${soong_dump_vars[3]}"
    local addition="${soong_dump_vars[4]}"
    local platform=android
    local debug=uart0
    local sigmode=none
    local securemode=none
    local programmermode=none
    local packpath=$lichee_top_path/build
    local addtion_files=""
    local key_path=$android_top_path/vendor/security/toc_keys
    local mixed_fw
    local fastboot=false
    local output_resources=false
    local from_resources
    local android_grf_build=${ANDROID_GRF_BUILD}
    local opt_args

    while getopts "i:c:p:b:dsvghwtf:o" arg; do
        case $arg in
            i)
                ic=$OPTARG
                ;;
            c)
                chip=$OPTARG
                ;;
            p)
                platform=$OPTARG
                ;;
            b)
                board=$OPTARG
                ;;
            d)
                debug=card0
                ;;
            s)
                sigmode=sig
                ;;
            v)
                securemode=secure
                ;;
            h)
                _package_usage
                return 0
                ;;
            w)
                programmermode=programmer
                ;;
            t)
                opt_args="${@:${OPTIND}:1}"
                mixed_fw=dragonboard
                if [ -n "${opt_args}" ] && [ "${opt_args:0:1}" != "-" ]; then
                    mixed_fw="${opt_args}"
                    OPTIND=$((OPTIND+1))
                fi
                ;;
            f)
                from_resources=$OPTARG
                ;;
            o)
                output_resources=true
                ;;
            ?)
                return 1
                ;;
        esac
    done

    for f in $addition; do
        [[ "$f" =~ : ]] && \
        addtion_files+=" $android_top_path/${f/:*}:$lichee_top_path/out/pack_out/${f#*:}" || \
        addtion_files+=" $android_top_path/$f:$lichee_top_path/out/pack_out/$(basename $f)"
    done

    if [ "$android_grf_build" == "true" ]; then
        local merged_target_files=$OUT/grf_target/merged_target_files.zip

        echo "extract bootloader resources"
        rm -rf $OUT/grf_target/BOOTLOADER
        unzip -q -o -d $OUT/grf_target/ $merged_target_files BOOTLOADER/*

        (
            cd $OUT/grf_target/IMAGES
            [ -e ../BOOTLOADER/vmlinux  ] && ln -sf ../BOOTLOADER/vmlinux  vmlinux
            [ -e ../BOOTLOADER/misc.img ] && ln -sf ../BOOTLOADER/misc.img misc.img
        )

        local kernel=$(_loadconfig LICHEE_KERN_VER $OUT/grf_target/BOOTLOADER/.buildconfig)
        local arch=$(_loadconfig LICHEE_ARCH $OUT/grf_target/BOOTLOADER/.buildconfig)

        [ -n "$arch" ] && arch="-a $arch"

        ENV_SKIP_LOAD_DEFCONFIG=true \
        $android_top_path/longan/build.sh autoconfig -i $ic -o android -b $board -k $kernel $arch

        from_resources=$OUT/grf_target/BOOTLOADER
    fi

    if [ "$output_resources" == "true" ]; then
        (
            echo "pack output bootloader resources"
            cd $packpath
            PACK_MIXED_FIRMWARE=${mixed_fw} \
            ./pack -a "$addtion_files" -i $ic -c $chip -p $platform -b $board -d $debug -s $sigmode -v $securemode -w $programmermode --platform_version ${platform_version} --key_path ${key_path} --output_resources true
        )
        return $?
    elif [ -n "$from_resources" ]; then
        (
            echo "pack from bootloader resources"
            cd $packpath
            ANDROID_IMAGE_OUT=$OUT/grf_target/IMAGES \
            PACK_MIXED_FIRMWARE=${mixed_fw} \
            ./pack -a "$addtion_files" -i $ic -c $chip -p $platform -b $board -d $debug -s $sigmode -v $securemode -w $programmermode --platform_version ${platform_version} --key_path ${key_path} --from_resources "$from_resources"
        )
        return $?
    fi

    (
        cd $packpath
        PACK_MIXED_FIRMWARE=${mixed_fw} \
        ./pack -a "$addtion_files" -i $ic -c $chip -p $platform -b $board -d $debug -s $sigmode -v $securemode -w $programmermode --platform_version ${platform_version} --key_path ${key_path}
    )

    return $?
}

# pack image
function pack()
{
    local device_dir=$(_get_device_dir)
    local ANDROID_IMAGE_OUT=""

    if [ -f $device_dir/package.sh ]; then
        sh $device_dir/package.sh $*
        [ $? -ne 0 ] && return 1
    else
        #verity_data_init

        OPTIND=1
        ANDROID_IMAGE_OUT=$OUT \
        _package $@
        [ $? -ne 0 ] && return 1
    fi
    return 0
}

function _fex_copy()
{
    if [ -e $1 ]; then
        cp -vf $1 $2
    else
        echo $1" not exist"
    fi
}

function _truncate_zip()
{
  local zip_path=$1
  local filesize=$(stat -c%s "${zip_path}")
  local truncatesize=0
  if [[ $(( filesize % 4096 )) -ne 0 ]]; then
    : $(( truncatesize = (filesize + 4095) & -4096 ))
    local len=$(printf "%04x" $((truncatesize-filesize)))
    local lenstr="\\x${len:2:2}\\x${len:0:2}"
    printf ${lenstr} | dd of=${zip_path} bs=1 seek=$(( filesize - 2 ))
    python -c "open(\"${zip_path}\", 'a').truncate(${truncatesize})"
  fi
}

# update uboot into target-files.zip
function update_uboot()
{
    echo "update custom image"
    echo "copy fex into $1"
    rm -rf IMAGES BOOTLOADER
    mkdir ./IMAGES
    local fex_out=$lichee_top_path/out/pack_out

    if [ "$(get_build_var PRODUCT_VIRTUAL_AB_OTA 2>/dev/null)" = "true" ]; then
        _fex_copy $fex_out/boot-resource.fex ./boot-resource.fex
        _fex_copy $fex_out/env.fex ./env.fex
        _fex_copy $fex_out/boot0_nand.fex ./boot0_nand.fex
        _fex_copy $fex_out/boot0_sdcard.fex ./boot0_sdcard.fex
        _fex_copy $fex_out/boot0_ufs.fex ./boot0_ufs.fex
        _fex_copy $fex_out/toc0_ufs.fex ./toc0_ufs.fex
        _fex_copy $fex_out/boot_package.fex ./u-boot.fex
        _fex_copy $fex_out/toc1.fex ./toc1.fex
        _fex_copy $fex_out/toc0.fex ./toc0.fex
        local zip_path="./IMAGES/custom.img"
        zip -q -m ${zip_path} boot-resource.fex env.fex boot0_nand.fex boot0_sdcard.fex u-boot.fex toc1.fex toc0.fex toc0_ufs.fex boot0_ufs.fex
        _truncate_zip ${zip_path}
    else
        _fex_copy $fex_out/boot-resource.fex ./IMAGES/boot-resource.fex
        _fex_copy $fex_out/env.fex ./IMAGES/env.fex
        _fex_copy $fex_out/boot0_nand.fex ./IMAGES/boot0_nand.fex
        _fex_copy $fex_out/boot0_sdcard.fex ./IMAGES/boot0_sdcard.fex
        _fex_copy $fex_out/boot0_ufs.fex ./IMAGES/boot0_ufs.fex
        _fex_copy $fex_out/toc0_ufs.fex ./IMAGES/toc0_ufs.fex
        _fex_copy $fex_out/boot_package.fex ./IMAGES/u-boot.fex
        _fex_copy $fex_out/toc1.fex ./IMAGES/toc1.fex
        _fex_copy $fex_out/toc0.fex ./IMAGES/toc0.fex
    fi
    zip -q -r -m $1 ./IMAGES && \
    rm -rf IMAGES

    [ $? -ne 0 ] && return 1

    local resources=$(readlink -f $fex_out)
    [ -z "$resources" -o ! -d "$resources" ] && return 1

    echo "update bootloader image"
    cp -rax $resources BOOTLOADER
    zip -q -r -m $1 BOOTLOADER
    rm -rf BOOTLOADER
}

# pack for dist
function pack4dist()
{
    # Found out the number of cores we can use
    local jn=$(nproc --all)
    [ $jn -gt 8 ] && jn=$((jn/2))

    local android_grf_build=${ANDROID_GRF_BUILD}
    local android_grf_merge_param=${ANDROID_GRF_MERGE_PARAM}
    local make_param=(-j $jn --dist "${@}")

    [ "$android_grf_build" == "true" ] && make_param+=(-m $android_grf_merge_param --skip-merge)

    make ${make_param[@]}
}

function _read_var()
{
    local TMP=$3
    if [ -z $TMP ]; then
        read -p "please enter $1($2): " TMP
    else
        echo "$1=${TMP}"
    fi
    eval $1="${TMP:=\"$2\"}"
}

# create new device
function clone()
{
    if [ $# -ne 0 -a $# -ne 5 ]; then
        echo "don't enter any params or use:"
        echo "    clone <DEVICE> <PRODUCT> <BOARD> <MODEL> <DENSITY>"
        return
    fi
    if [ -z "${android_device_path}" ]; then
        echo "please launch first"
        return
    fi

    local source_device_path=`python -c "import os.path; print os.path.relpath('${android_device_path}', '${android_top_path}')"`
    _soong_ui_dumpvars "TARGET_DEVICE TARGET_PRODUCT PRODUCT_BOARD PRODUCT_MODEL"
    [ $? -ne 0 ] && return 1

    local source_device="${soong_dump_vars[0]}"
    local source_product="${soong_dump_vars[1]}"
    local source_board="${soong_dump_vars[2]}"
    local source_model="${soong_dump_vars[3]}"

    # PRODUCT_DEVICE
    _read_var PRODUCT_DEVICE ${source_device} $1
    if [ ${source_device} == ${PRODUCT_DEVICE} ]; then
        echo "don't have the same device name!"
        return
    fi
    # PRODUCT_NAME
    _read_var PRODUCT_NAME ${source_product} $2
    if [ ${source_product} == ${PRODUCT_NAME} ]; then
        echo "don't have the same product name!"
        return
    fi
    # config
    _read_var PRODUCT_BOARD "${source_board}" $3
    _read_var PRODUCT_MODEL "${source_model}" $4
    density=`sed -n 's/.*ro\.sf\.lcd_density=\([0-9]\+\).*/\1/p' ${android_device_path}/${source_product}.mk`
    _read_var DENSITY ${density} $5
    # 160(mdpi) 213(tvdpi) 240(hdpi) 320(xhdpi) 400(400dpi) 480(xxhdpi) 560(560dpi) 640(xxxhdpi)
    if [ $DENSITY -lt 186 ]; then
        PRODUCT_AAPT_PREF_CONFIG=mdpi
    elif [ $DENSITY -lt 226 ]; then
        PRODUCT_AAPT_PREF_CONFIG=tvdpi
    elif [ $DENSITY -lt 280 ]; then
        PRODUCT_AAPT_PREF_CONFIG=hdpi
    elif [ $DENSITY -lt 360 ]; then
        PRODUCT_AAPT_PREF_CONFIG=xhdpi
    elif [ $DENSITY -lt 440 ]; then
        PRODUCT_AAPT_PREF_CONFIG=400dpi
    elif [ $DENSITY -lt 520 ]; then
        PRODUCT_AAPT_PREF_CONFIG=xxhdpi
    elif [ $DENSITY -lt 600 ]; then
        PRODUCT_AAPT_PREF_CONFIG=560dpi
    else
        PRODUCT_AAPT_PREF_CONFIG=xxxhdpi
    fi

    TARGET_PATH=${android_device_path}/${PRODUCT_DEVICE}
    if [ -e ${TARGET_PATH} ]; then
        read -p "${TARGET_PATH} is already exists, delete it?(y/n)"
        case ${REPLY} in
            [Yy])
                echo "delete"
                rm -rf ${TARGET_PATH}
                ;;
            [Nn])
                echo "do nothing"
                return
                ;;
            *)
                echo "do nothing"
                return
                ;;
        esac
    fi
    cp -r ${android_device_path}/${source_device} ${TARGET_PATH}
    # create device
    sed -i "/PRODUCT_MAKEFILES/a\    \$(LOCAL_DIR)/${PRODUCT_NAME}.mk \\\\" ${android_device_path}/AndroidProducts.mk
    sed -i "/COMMON_LUNCH_CHOICES/a\    ${PRODUCT_NAME}-user \\\\" ${android_device_path}/AndroidProducts.mk
    sed -i "/COMMON_LUNCH_CHOICES/a\    ${PRODUCT_NAME}-userdebug \\\\" ${android_device_path}/AndroidProducts.mk
    sed -i "/COMMON_LUNCH_CHOICES/a\    ${PRODUCT_NAME}-eng \\\\" ${android_device_path}/AndroidProducts.mk
    cp ${android_device_path}/${source_product}.mk ${android_device_path}/${PRODUCT_NAME}.mk

    sed -i "s|${source_device}|${PRODUCT_DEVICE}|g" ${android_device_path}/${PRODUCT_NAME}.mk
    sed -i "s|${source_product}|${PRODUCT_NAME}|g" ${android_device_path}/${PRODUCT_NAME}.mk
    sed -i "s|\(PRODUCT_BOARD := \).*|\1${PRODUCT_BOARD}|g" ${android_device_path}/${PRODUCT_NAME}.mk
    sed -i "s|\(PRODUCT_MODEL := \).*|\1${PRODUCT_MODEL}|g" ${android_device_path}/${PRODUCT_NAME}.mk
    sed -i "s|\(ro\.sf\.lcd_density=\).*|\1${DENSITY}|g" ${android_device_path}/${PRODUCT_NAME}.mk
    sed -i "s|\(PRODUCT_AAPT_PREF_CONFIG :=\).*|\1${PRODUCT_AAPT_PREF_CONFIG}|g" ${android_device_path}/${PRODUCT_NAME}.mk

    echo -e "\033[31mclone done\033[0m"
}

function _hook_function_inject()
{
    local orig_func init_func done_func error_act action

    unset OPTIND

    while getopts 'f:s:e:a:h' opt; do
        case $opt in
            f)
                orig_func=$OPTARG
                ;;
            s)
                init_func=$OPTARG
                ;;
            e)
                done_func=$OPTARG
                ;;
            a)
                error_act=$OPTARG
                ;;
            h)
                printf "function star/end inject hook\n"
                ;;
        esac
    done

    [ -z "$orig_func" ] && return 0
    [ -z "$init_func" ] && \
    [ -z "$done_func" ] && return 0

    [ "$error_act" == "b" ] && action="\t[ \$? -ne 0 ] \&\& return 1"

    local pattern
    [ -n "$init_func" ] && pattern+=";s|^{|{\n\t$init_func \"\$@\"\n$action|"
    [ -n "$done_func" ] && pattern+=";s|^}|$action\n\t$done_func \"\$@\"\n}|"

    local TEMP_FUNC="$(declare -f $orig_func | sed -e "$pattern")"
    eval "$TEMP_FUNC"
}

function _update_build_config()
{
    unset ANDROID_LUNCH_STAGE
    _soong_ui_dumpvars "TARGET_BOARD_IC PRODUCT_BOARD"
    local ic="${soong_dump_vars[0]}"
    local board="${soong_dump_vars[1]}"
    lichee_build_config="$lichee_top_path/.buildconfig $lichee_top_path/out/$ic/$board/android/.buildconfig"
    android_device_path=$(dirname $(find ${android_top_path}/device -name ${TARGET_PRODUCT}.mk))
}

function _set_lunch_state()
{
    export ANDROID_LUNCH_STAGE=true
}

_hook_function_inject -f lunch -s _set_lunch_state -e _update_build_config -a b

function _check_disclaimer()
{
    $(dirname $(readlink -f ${BASH_SOURCE[0]}))/disclaimer/disclaimer.sh
    if [ $? -ne 0 ]; then
        local fun_list file_list
        file_list=$(echo ${BASH_SOURCE[@]} | xargs -n 1 | sort | uniq)
        fun_list+=" $(sed -n "s/^\s*function\s\+\([^(,), ]\+\).*$/\1/p" $file_list)"

        for i in $fun_list; do
            unset -f $i
        done

        unset android_top_path
        unset android_device_path
        unset lichee_top_path
        unset lichee_build_config

        return 1
    fi
}

_hook_function_inject -f addcompletions -s _check_disclaimer -e vendor_help -a b

function _copy_orgin_function()
{
    local old_func="$1"
    local new_func="$2"
    local TEMP_FUNC="$(declare -f $old_func | sed "1s|$old_func|$new_func|g")"
    eval "$TEMP_FUNC"
}

_copy_orgin_function "make" "_origin_make"

function _parsing_target_files()
{
    # parsing target file soure param, use sdk? path? zip?
    local source_path="$1"
    local target_files_source
    local target_files_from_sdk=false
    local target_files_from_path=false
    local target_files_from_file=false
    local parsing_path_list=(BOOT IMAGES INIT_BOOT META OTA PREBUILT_IMAGES ROOT VENDOR VENDOR_BOOT VENDOR_DLKM)

    if [ -n "$source_path" ]; then
        if [ -d "$source_path" ]; then
            if [ -f $source_path/device/softwinner/common/vendorsetup.sh ] && [ -f $source_path/build/make/core/envsetup.mk ]; then
                target_files_from_sdk="true"
            else
                target_files_from_path=true
                for d in ${parsing_path_list[@]}; do
                    if [ ! -d $source_path/$d ]; then
                        echo "Not a valid target file path" >&2
                        target_files_from_path=false
                        break
                    fi
                done
            fi
        elif [ -f "$source_path" ]; then
            target_files_from_file=true
            if [ "${source_path:0-4}" != ".zip" ]; then
                target_files_from_file=false
            else
                for d in ${parsing_path_list[@]}; do
                    unzip -l $source_path | grep -q " $d/"
                    if [ $? -ne 0 ]; then
                        echo "Not a valid target file zip achivement" >&2
                        target_files_from_file=false
                        break
                    fi
                done
            fi
        else
            echo "Not a valid target file source, please check!" >&2
            return 1
        fi

        if [ "$target_files_from_sdk" == "true" ]; then
            target_files_source="sdk"
        fi

        if [ "$target_files_from_path" == "true" ]; then
            target_files_source="path"
        fi

        if [ "$target_files_from_file" == "true" ]; then
            target_files_source="file"
        fi

        if [ -z "$target_files_source" ]; then
            echo "Parsing target file source fail, not a valid sdk, path or file, please check!" >&2
            return 1
        fi
    fi
    echo "$target_files_source"
    return 0
}

function _build_grf_target_files_wrapper()
{
    local sdk_path="$1"
    local lunch_option="$2"
    local make_param="$3"
    local pack_param=(-d -v -o)
    local test_system

    cd $sdk_path
    if [ "$(readlink -f $(pwd))" != "$android_top_path" ]; then
        source build/envsetup.sh
        [ $? -ne 0 ] && return 1
    fi

    if [ "$TARGET_PRODUCT-$TARGET_BUILD_VARIANT" != "$lunch_option" ]; then
        lunch $lunch_option
        [ $? -ne 0 ] && return 1
    fi

    _soong_ui_dumpvars "TARGET_BOARD_IC TARGET_BOARD_KERN_VER PRODUCT_BOARD BOARD_KERNEL_ARCH PRODUCT_OUT"
    [ $? -ne 0 ] && return 1

    if [ "$INCLUDE_DRAGONBOARD" == "true" ]; then
        test_system="dragonboard"
        pack_param+=(-t $test_system)
    elif [ "$INCLUDE_DRAGONABTS" == "true" ]; then
        test_system="dragonabts"
        pack_param+=(-t $test_system)
    fi

    if [ "$SKIP_BSP_BUILD" != "true" ] && [ "$CONFIG_AW_BUILD_FRAMEWORK_TARGET_FILE_ONLY" != "true" ]; then
        local ic="${soong_dump_vars[0]}"
        local kernel="${soong_dump_vars[1]}"
        local board="${soong_dump_vars[2]}"
        local arch="${soong_dump_vars[3]}"

        # to suport linux-x.y or x.y value config
        kernel="linux-${kernel#linux-}"
        [ -n "$arch" ] && arch="-a $arch"

        if [ -n "$test_system" ]; then
            ./longan/build.sh autoconfig -i $ic -o $test_system -b $board -k $kernel $arch
            [ $? -ne 0 ] && return 1

            [ "$SKIP_DRAGON_CLEAN" != "true" ] && \
            ./longan/build.sh distclean

            ./longan/build.sh
            [ $? -ne 0 ] && return 1
        fi

        ./longan/build.sh autoconfig -i $ic -o android -b $board -k $kernel $arch
        [ $? -ne 0 ] && return 1

        [ "$SKIP_BSP_CLEAN" != "true" ] &&
        ./longan/build.sh distclean

        ./longan/build.sh
        [ $? -ne 0 ] && return 1
    fi

    [ "$SKIP_ANDROID_CLEAN" != "true" ] &&
    _origin_make installclean

    local vendor_boot_debug_img="${soong_dump_vars[4]}/vendor_boot-debug.img"
    _origin_make "${make_param[@]}" target-files-package otatools-package aw-fake-package ${vendor_boot_debug_img}
    [ $? -ne 0 ] && return 1

    local target_product="${TARGET_PRODUCT}"
    local target_files_path=($(find $OUT/obj/PACKAGING/target_files_intermediates -maxdepth 1 -name "${target_product}-target_files-*" -type d))
    [ -z "$target_files_path" ] && return 1

    if [ "$CONFIG_AW_BUILD_FRAMEWORK_TARGET_FILE_ONLY" != "true" ]; then
        pack "${pack_param[@]}"
        [ $? -ne 0 ] && return 1

        local resources=$(readlink -f $lichee_top_path/out/pack_out)
        [ -z "$resources" -o ! -d "$resources" ] && return 1

        cp -rax $resources $target_files_path/BOOTLOADER
        cp -rax $OUT/misc.img $target_files_path/BOOTLOADER/misc.img
        [ -e $OUT/vmlinux ] && cp -rax $OUT/vmlinux $target_files_path/BOOTLOADER/vmlinux
        cp -rax $OUT/vendor_boot-debug.img $target_files_path/IMAGES/vendor_boot-debug.img

        (
            cd $target_files_path/
            zip -q -r $target_files_path.zip BOOTLOADER
            zip -q $target_files_path.zip IMAGES/vendor_boot-debug.img
        )
        [ $? -ne 0 ] && return 1
    fi

    echo $target_files_path > $android_top_path/.target_files_path
    return 0
}

# build grf target file from sdk
function build_grf_target_files()
{
    _wrap_build _build_grf_target_files_wrapper "$@"
}

function _make_wrapper()
{
    local old_param=("$@")
    local new_param p
    local replace_list
    local merge_param
    local pack_param i j
    local ANDROID_GRF_SKIP_BSP_CLEAN=false
    local ANDROID_GRF_SKIP_BSP_BUILD=false
    local ANDROID_GRF_SKIP_VENDOR_CLEAN=false
    local ANDROID_GRF_SKIP_VENDOR_BUILD=false
    local ANDROID_GRF_SKIP_FRAMEWORK_BUILD=false
    local ANDROID_GRF_SKIP_MERGE=false
    local ANDROID_GRF_INCLUDE_DRAGONBOARD=false
    local ANDROID_GRF_INCLUDE_DRAGONABTS=false
    local ANDROID_DIST_BUILD=false

    unset ANDROID_GRF_BUILD ANDROID_GRF_MERGE_PARAM
    if [ "$(readlink -f $(pwd))" != "$android_top_path" ]; then
        env make "${old_param[@]}"
        return $?
    fi

    for ((i=0;i<${#old_param[@]};i++)); do
        p=${old_param[$i]}
        case "$p" in
            "-C")
                env make "${old_param[@]}"
                return $?
                ;;
            "-m")
                export ANDROID_GRF_BUILD=true
                j=$((i+1))
                p=${old_param[$j]}
                if [ "${p:0:1}" != "-" ]; then
                    merge_param="$p"
                    export ANDROID_GRF_MERGE_PARAM=$merge_param
                    i=$j
                fi
                ;;
            "--skip-bsp-clean")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_SKIP_BSP_CLEAN=true
                ;;
            "--skip-bsp-build")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_SKIP_BSP_BUILD=true
                ;;
            "--skip-vendor-clean")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_SKIP_VENDOR_CLEAN=true
                ;;
            "--skip-vendor-build")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_SKIP_VENDOR_BUILD=true
                ;;
            "--skip-framework-build")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_SKIP_FRAMEWORK_BUILD=true
                ;;
            "--skip-merge")
                [ "$ANDROID_GRF_BUILD" == "true" ] && {
                    ANDROID_GRF_SKIP_VENDOR_BUILD=true
                    ANDROID_GRF_SKIP_FRAMEWORK_BUILD=true
                    ANDROID_GRF_MERGE=true
                }
                ;;
            "--include-dragonboard")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_INCLUDE_DRAGONBOARD=true
                ;;
            "--include-dragonabts")
                [ "$ANDROID_GRF_BUILD" == "true" ] && \
                ANDROID_GRF_INCLUDE_DRAGONABTS=true
                ;;
            "--dist")
                ANDROID_DIST_BUILD=true
                j=$i
                while true; do
                    j=$((j+1))
                    p=${old_param[$j]}
                    case $p in
                        "-d"|"-v")
                            pack_param+=($p)
                            i=$j
                            ;;
                        "-t")
                            pack_param+=($p)
                            p=${old_param[$((j+1))]}
                            if [ -n "$p" ] && [ "${p:0:1}" != "-" ]; then
                                case $p in
                                    dragonboard)
                                        [ "$ANDROID_GRF_BUILD" == "true" ] && \
                                        ANDROID_GRF_INCLUDE_DRAGONBOARD=true
                                        ;;
                                    dragonabts)
                                        [ "$ANDROID_GRF_BUILD" == "true" ] && \
                                        ANDROID_GRF_INCLUDE_DRAGONABTS=true
                                        ;;
                                    *)
                                        echo "unsupport test system: $p"
                                        return 1
                                        ;;
                                esac
                                pack_param+=($p)
                                j=$((j+1))
                            fi
                            i=$j
                            ;;
                        *)
                            break
                            ;;
                    esac
                done
                ;;
            *)
                new_param+=("$p")
                ;;
        esac
    done

    local target_product=${TARGET_PRODUCT}
    local target_files_source
    local target_images_out target_images_zip origin_target_files

    [ -z "$OUT" ] && echo "Please lunch your product first" && return 1
    if [ "$ANDROID_GRF_BUILD" != "true" ]; then
        if [ "$ANDROID_DIST_BUILD" != "true" ]; then
            _origin_make "${old_param[@]}"
            return $?
        fi

        _origin_make "${new_param[@]}" target-files-package otatools-package aw-fake-package
        [ $? -ne 0 ] && return 1

        origin_target_files=$(ls -t $OUT/obj/PACKAGING/target_files_intermediates/${target_product}-target_files-*.zip | head -n 1)
        target_images_out=$OUT
        target_images_zip=$OUT/image_file.zip
    else
        local grf_target_path=$OUT/grf_target
        origin_target_files=$grf_target_path/merged_target_files.zip
        target_images_out=$grf_target_path/IMAGES
        target_images_zip=$grf_target_path/merged_images_files.zip

        mkdir -p $OUT
        if [ -n "$merge_param" ]; then
            echo "Parsing merge param from command line: -m $merge_param"
            target_files_source=$(_parsing_target_files "$merge_param")
        elif [ -n "$ANDROID_FROZEN_TARGET_FILE" ]; then
            merge_param="$ANDROID_FROZEN_TARGET_FILE"
            echo "Parsing merge param from env: ANDROID_FROZEN_TARGET_FILE=$ANDROID_FROZEN_TARGET_FILE"
            target_files_source=$(_parsing_target_files "$merge_param")
        else
            merge_param="$(find target_file -regextype posix-basic -regex "target_file/${target_product}-\(signed_\)\{0,1\}target_files-.*zip" | head -n 1)"
            echo "Parsing merge param from default path: $merge_param"
            target_files_source=$(_parsing_target_files "$merge_param")
        fi

        if [ $? -ne 0 ] || [ -z "$target_files_source" ]; then
            echo "Parsing merge param fail, please check!"
            return 1
        fi

        touch $android_top_path/longan/.disclaimer_accpet
        case $target_files_source in
            "file"|"path")
                vendor_target_files=$merge_param
                ;;
            "sdk")
                if [ "$ANDROID_GRF_SKIP_VENDOR_BUILD" != "true" ]; then
                    local api_shipping_level=$(CONFIG_AW_BUILD_FRAMEWORK_TARGET_FILE_ONLY=true get_build_var PRODUCT_SHIPPING_API_LEVEL)
                    (
                        touch $merge_param/.disclaimer_accpet
                        touch $merge_param/longan/.disclaimer_accpet
                        INCLUDE_DRAGONBOARD=$ANDROID_GRF_INCLUDE_DRAGONBOARD \
                        INCLUDE_DRAGONABTS=$ANDROID_GRF_INCLUDE_DRAGONABTS \
                        SKIP_BSP_CLEAN=$ANDROID_GRF_SKIP_BSP_CLEAN \
                        SKIP_BSP_BUILD=$ANDROID_GRF_SKIP_BSP_BUILD \
                        SKIP_ANDROID_CLEAN=$ANDROID_GRF_SKIP_VENDOR_CLEAN \
                        CONFIG_AW_BUILD_VENDOR_TARGET_FILE_ONLY=true \
                        CONFIG_AW_GRF_API_LEVEL=$api_shipping_level \
                        build_grf_target_files "$merge_param" "$TARGET_PRODUCT-$TARGET_BUILD_VARIANT" "$new_param"
                        exit $?
                    )
                    if [ $? -ne 0 ]; then
                        echo "build target file from sdk file, please check!"
                        return 1
                    fi
                fi
                vendor_target_files=$(cat $merge_param/.target_files_path 2>/dev/null)
                ;;
            "*")
                ;;
        esac

        local framework_boot_file=$OUT/frozen-boot.raw
        local framework_boot_hash=$(md5sum $framework_boot_file 2>/dev/null | awk '{print $1}')
        local vendor_boot_file=$vendor_target_files/IMAGES/boot.img
        if [ ! -d $vendor_target_files ]; then
            unzip -q -o -d $grf_target_path/tmp $vendor_target_files IMAGES/boot.img
            vendor_boot_file=$OUT/grf_target/tmp/IMAGES/boot.img
        fi

        local vendor_boot_hash=$(md5sum $vendor_boot_file 2>/dev/null | awk '{print $1}')
        if [ "$framework_boot_hash" != "$vendor_boot_hash" ]; then
            cp $vendor_boot_file $framework_boot_file
        fi

        if [ "$ANDROID_GRF_SKIP_FRAMEWORK_BUILD" != "true" ]; then
            CONFIG_AW_BUILD_FRAMEWORK_TARGET_FILE_ONLY=true \
            _origin_make "${new_param[@]}" target-files-package otatools-package aw-fake-package
            [ $? -ne 0 ] && return 1
        fi

        local framework_target_files=($(find $OUT/obj/PACKAGING/target_files_intermediates -maxdepth 1 -name "${target_product}-target_files-*" -type d))

        if [ ${#framework_target_files[@]} -eq 0 ]; then
            echo "No framework target file found in current sdk!"
            return 1
        fi

        if [ ${#framework_target_files[@]} -gt 1 ]; then
            echo "Multi framework target file found in current sdk!"
            return 1
        fi

        if [ "$ANDROID_GRF_MERGE" != "true" ]; then
            rm -rf $grf_target_path
            mkdir -p $grf_target_path

            merge_target_files --framework-target-files ${framework_target_files} \
                               --vendor-target-files ${vendor_target_files} \
                               --output-target-files ${origin_target_files}

            [ $? -ne 0 ] && return 1
        fi

        mkdir -p $target_images_out $grf_target_path/tmp/framework/META $grf_target_path/tmp/vendor/META $grf_target_path/tmp/new/META

        echo "update misc_info.txt for ${origin_target_files}"
        unzip -q -o ${origin_target_files} META/misc_info.txt -d $grf_target_path/tmp/merge

        if [ "${framework_target_files:0-4}" == ".zip" ]; then
            unzip -q -o ${framework_target_files} META/misc_info.txt -d $grf_target_path/tmp/framework
        else
            cp ${framework_target_files}/META/misc_info.txt $grf_target_path/tmp/framework/META/misc_info.txt
        fi

        if [ "${vendor_target_files:0-4}" == ".zip" ]; then
            unzip -q -o ${vendor_target_files} META/misc_info.txt -d $grf_target_path/tmp/vendor
        else
            cp ${vendor_target_files}/META/misc_info.txt $grf_target_path/tmp/vendor/META/misc_info.txt
        fi

        cat $grf_target_path/tmp/merge/META/misc_info.txt \
            $grf_target_path/tmp/vendor/META/misc_info.txt \
            $grf_target_path/tmp/framework/META/misc_info.txt | awk -F= '!a[$1]++'  > $grf_target_path/tmp/new/META/misc_info.txt

        (cd $grf_target_path/tmp/new  && zip -q -r ${origin_target_files} META/misc_info.txt)

        [ $? -ne 0 ] && return 1

        rm -rf $grf_target_path/tmp

        if [ "$ANDROID_DIST_BUILD" != "true" ]; then
            echo "images from target files ${origin_target_files}"
            img_from_target_files ${origin_target_files} ${target_images_zip}
            [ $? -ne 0 ] && return 1

            echo "unzip images to ${target_images_out}"
            unzip -q -o ${target_images_zip} -d ${target_images_out}
            [ $? -ne 0 ] && return 1

            return 0
        fi
    fi

    # handle dist build
    local keys_dir="vendor/security/app_keys"
    local nornal_target_files="$OUT/${TARGET_PRODUCT}-target_files.zip"
    local signed_target_files="$OUT/${TARGET_PRODUCT}-signed_target_files.zip"

    local final_target_files=$nornal_target_files
    local final_full_ota="$OUT/${TARGET_PRODUCT}-full_ota.zip"
    local final_inc_ota="$OUT/${TARGET_PRODUCT}-inc_ota.zip"
    local final_images="$OUT/target_images.zip"

    local old_target_files="$ANDROID_BUILD_TOP/old_target_files.zip"
    local ota_gen_param="--enable_vabc_xor true"

    local ota_apex_sign_param="--extra_apex_payload_key com.android.art.release.apex=vendor/security/app_keys/product_apex_payload.pem \
                                 --extra_apex_payload_key com.android.i18n.apex=vendor/security/app_keys/product_apex_payload.pem \
                                 --extra_apex_payload_key com.android.runtime.apex=vendor/security/app_keys/product_apex_payload.pem \
                                 --extra_apex_payload_key com.android.btservices.apex=vendor/security/app_keys/product_apex_payload.pem"

    rm -rf $nornal_target_files $signed_target_files $final_full_ota $final_inc_ota $final_images
    if [ -d $keys_dir ]; then
        final_target_files=$signed_target_files
        ota_gen_param+=" -k $keys_dir/releasekey"
        echo "sign target files apks for $origin_target_files"
        sign_target_files_apks $ota_apex_sign_param -d $keys_dir -o $origin_target_files $final_target_files

        [ $? -ne 0 ] && return 1
    else
        cp $origin_target_files $final_target_files
    fi

    echo "images from target files ${final_target_files}"
    img_from_target_files $final_target_files ${target_images_zip}
    [ $? -ne 0 ] && return 1

    echo "unzip images to ${target_images_out}"
    unzip -q -o ${target_images_zip} -d ${target_images_out}
    [ $? -ne 0 ] && return 1

    pack "${pack_param[@]}" && \
    update_uboot $final_target_files && \
    ota_from_target_files $ota_gen_param $final_target_files $final_full_ota

    [ $? -ne 0 ] && return 1

    if [ -f $old_target_files ]; then
        ota_from_target_files $ota_gen_param -i $old_target_files $final_target_files $final_inc_ota
        [ $? -ne 0 ] && return 1
    fi

    echo -e "target files package: \033[31m$final_target_files\033[0m"
    echo -e "full ota zip: \033[31m$final_full_ota\033[0m"
    if [ -f $final_inc_ota ]; then
        echo -e "inc ota zip: \033[31m$final_inc_ota\033[0m"
    fi

    local ota_json_script_path="bootable/recovery/updater_sample/tools/gen_update_config"
    if [ -f $ota_json_script_path ]; then
        if [ "$(get_build_var PRODUCT_VIRTUAL_AB_OTA 2>/dev/null)" = "true" ]; then
            local download_path="file:///data/ota_package/update.zip"
            local ota_json_path="$OUT/ota_virtual_ab.json"
            PYTHONPATH=$ANDROID_BUILD_TOP/build/make/tools/releasetools:$PYTHONPATH $ota_json_script_path --ab_install_type=STREAMING $final_full_ota $ota_json_path $download_path
            if [ -f $inc_ota ]; then
                local  ota_inc_json_path="$OUT/ota_virtual_ab_inc.json"
                PYTHONPATH=$ANDROID_BUILD_TOP/build/make/tools/releasetools:$PYTHONPATH $ota_json_script_path --ab_install_type=STREAMING $final_inc_ota $ota_inc_json_path $download_path
            fi
        fi
    fi

    return 0
}

# allwinner make wrapper to support android grf build
function make()
{
    _wrap_build _make_wrapper "$@"
}

# reset all local changes & update to latest version
function sdkupdate()
{
    (
        cd $android_top_path/.repo/manifests
        echo ==== ".repo/manifests"
        git reset --hard $(git rev-parse --abbrev-ref @{u})
        git clean -xdf
        cd $android_top_path
        repo forall -p -c 'git reset --hard $(git rev-parse --abbrev-ref @{u}); git clean -xdf'
        repo sync --force-sync --no-clone-bundle --force-remove-dirty
        repo forall -p -c 'git clean -xdf'
    )
    source $android_top_path/build/envsetup.sh
}

_vendor_env_setup
