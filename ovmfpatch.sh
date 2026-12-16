#!/usr/bin/env bash

if [ "$EUID" != 0 ]; then
    faillock --reset
    sudo -E "$0" "$@"
    exit $?
fi

if [[ ! -f vars.sh ]]; then
  echo -e "$(pwd)/\e[1mvars.sh\e[0m does not exist, aborting..."
  exit 0
else
  echo -e "$(pwd)/\e[1mvars.sh\e[0m found."
  source vars.sh
fi

SCRIPT_DIR="$(pwd)"
EDK2_DEST="/usr/share/edk2/ovmf"
CODE_FILE="OVMF_CODE_4M.patched.qcow2"
VARS_FILE="OVMF_VARS_4M.empty.qcow2"
VARS_FILE_2="OVMF_VARS_4M.patched.qcow2"
CODE_DEST="${EDK2_DEST}/${CODE_FILE}"
VARS_DEST="${EDK2_DEST}/${VARS_FILE}"
VARS_DEST_2="${EDK2_DEST}/${VARS_FILE_2}"

numbers=(
  "01" "02" "03" "04" "05" "06" "07" "08" "09" "10" "11" "12"
)

get_random_element() {
  local array=("$@")
  echo "${array[RANDOM % ${#array[@]}]}"
}

get_random_string() { head /dev/urandom | tr -dc 'A-Z'    | head -c "$1"; }
get_random_serial() { head /dev/urandom | tr -dc 'A-Z0-9' | head -c "$1"; }
get_random_dec()    { head /dev/urandom | tr -dc '0-9'    | head -c "$1"; }
get_random_hex()    { head /dev/urandom | tr -dc '0-9A-F' | head -c "$1"; }

get_new_string() {
  local random_string=""
  local vowel_count=0
  while [ $vowel_count -ne $2 ]
  do
    random_string="$(get_random_string 100)"
    new_string=$(echo $random_string | sed -E 's/(.)\1+/\1/g' | head -c $1)
    vowel_count=$(echo $new_string | grep -io '[aeiou]' | wc -l)
  done
  prefix=$(echo $new_string | head -c 1)
  suffix=$(echo $new_string | tail -c ${#new_string} | tr '[A-Z]' '[a-z]')
}

get_new_string_57() {
  get_new_string "$(shuf -i 5-7 -n 1)" "$(shuf -i 1-4 -n 1)"
}
get_new_string_4() {
  get_new_string 4 "$(shuf -i 1-3 -n 1)"
}

if [[ ! -d ovmfbackup ]]; then
  echo -e "$(pwd)/\e[1movmfbackup\e[0m does not exist, clone started..."
  git clone --recursive --single-branch --branch edk2-stable202602 https://github.com/tianocore/edk2.git ovmfbackup
else
  echo -e "$(pwd)/\e[1movmfbackup\e[0m found."
fi

      file_SMPHD_ComponentName="$(pwd)/ovmf/MdeModulePkg/Bus/Pci/SdMmcPciHcDxe/ComponentName.c"
    file_EmmcDxe_ComponentName="$(pwd)/ovmf/MdeModulePkg/Bus/Sd/EmmcDxe/ComponentName.c"
      file_SdDxe_ComponentName="$(pwd)/ovmf/MdeModulePkg/Bus/Sd/SdDxe/ComponentName.c"
             file_MdeModulePkg="$(pwd)/ovmf/MdeModulePkg/MdeModulePkg.dec"
           file_OvmfPkgX64_dsc="$(pwd)/ovmf/OvmfPkg/OvmfPkgX64.dsc"
           file_OvmfPkgX64_fdf="$(pwd)/ovmf/OvmfPkg/OvmfPkgX64.fdf"
                     file_Dsdt="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Dsdt.asl"
                     file_Facp="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Facp.aslc"
                     file_Hpet="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Hpet.aslc"
                     file_Madt="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Madt.aslc"
                     file_Mcfg="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Mcfg.aslc"
      file_AcpiTables_Platform="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Platform.h"
                     file_Spcr="$(pwd)/ovmf/OvmfPkg/Bhyve/AcpiTables/Spcr.aslc"
             file_BhyveDefines="$(pwd)/ovmf/OvmfPkg/Bhyve/BhyveDefines.fdf.inc"
                  file_VbeShim="$(pwd)/ovmf/OvmfPkg/Bhyve/BhyveRfbDxe/VbeShim.c"
                 file_BhyveX64="$(pwd)/ovmf/OvmfPkg/Bhyve/BhyveX64.dsc"
   file_BhyveSmbiosPlatformDxe="$(pwd)/ovmf/OvmfPkg/Bhyve/SmbiosPlatformDxe/SmbiosPlatformDxe.c"
      file_OvmfOptHwComponents="$(pwd)/ovmf/OvmfPkg/Include/Dsc/OvmfOptHwComponents.dsc.inc"
        file_NetworkComponents="$(pwd)/ovmf/OvmfPkg/Include/Dsc/NetworkComponents.dsc.inc"
            file_UsbComponents="$(pwd)/ovmf/OvmfPkg/Include/Dsc/UsbComponents.dsc.inc"
           file_OvmfPkgDefines="$(pwd)/ovmf/OvmfPkg/Include/Fdf/OvmfPkgDefines.fdf.inc"
               file_Q35MchIch9="$(pwd)/ovmf/OvmfPkg/Include/IndustryStandard/Q35MchIch9.h"
file_QemuPciBridgeCapabilities="$(pwd)/ovmf/OvmfPkg/Include/IndustryStandard/QemuPciBridgeCapabilities.h"
         file_PBML_BdsPlatform="$(pwd)/ovmf/OvmfPkg/Library/PlatformBootManagerLib/BdsPlatform.c"
       header_PBML_BdsPlatform="$(pwd)/ovmf/OvmfPkg/Library/PlatformBootManagerLib/BdsPlatform.h"
        file_PBMLB_BdsPlatform="$(pwd)/ovmf/OvmfPkg/Library/PlatformBootManagerLibBhyve/BdsPlatform.c"
      header_PBMLB_BdsPlatform="$(pwd)/ovmf/OvmfPkg/Library/PlatformBootManagerLibBhyve/BdsPlatform.h"
                file_MemDetect="$(pwd)/ovmf/OvmfPkg/Library/PlatformInitLib/MemDetect.c"
             file_PIL_Platform="$(pwd)/ovmf/OvmfPkg/Library/PlatformInitLib/Platform.c"
                 file_PxeBcPcd="$(pwd)/ovmf/OvmfPkg/Library/PxeBcPcdProducerLib/PxeBcPcd.c"
         file_QemuBootOrderLib="$(pwd)/ovmf/OvmfPkg/Library/QemuBootOrderLib/QemuBootOrderLib.c"
       file_QemuFwCfgCacheInit="$(pwd)/ovmf/OvmfPkg/Library/QemuFwCfgLib/QemuFwCfgCacheInit.c"
             file_QemuFwCfgDxe="$(pwd)/ovmf/OvmfPkg/Library/QemuFwCfgLib/QemuFwCfgDxe.c"
         file_QemuFwCfgMmioDxe="$(pwd)/ovmf/OvmfPkg/Library/QemuFwCfgLib/QemuFwCfgMmioDxe.c"
         file_QemuFwCfgMmioPei="$(pwd)/ovmf/OvmfPkg/Library/QemuFwCfgLib/QemuFwCfgMmioPei.c"
             file_QemuFwCfgPei="$(pwd)/ovmf/OvmfPkg/Library/QemuFwCfgLib/QemuFwCfgPei.c"
             file_QemuFwCfgSec="$(pwd)/ovmf/OvmfPkg/Library/QemuFwCfgLib/QemuFwCfgSec.c"
      file_X86QemuLoadImageLib="$(pwd)/ovmf/OvmfPkg/Library/X86QemuLoadImageLib/X86QemuLoadImageLib.c"
               file_PlatformId="$(pwd)/ovmf/OvmfPkg/PlatformPei/PlatformId.c"
           file_FwBlockService="$(pwd)/ovmf/OvmfPkg/QemuFlashFvbServicesRuntimeDxe/FwBlockService.c"
                file_QemuFlash="$(pwd)/ovmf/OvmfPkg/QemuFlashFvbServicesRuntimeDxe/QemuFlash.c"
        file_QVD_ComponentName="$(pwd)/ovmf/OvmfPkg/QemuVideoDxe/ComponentName.c"
                   file_Driver="$(pwd)/ovmf/OvmfPkg/QemuVideoDxe/Driver.c"
        file_SmbiosPlatformDxe="$(pwd)/ovmf/OvmfPkg/SmbiosPlatformDxe/SmbiosPlatformDxe.c"
        file_VND_ComponentName="$(pwd)/ovmf/OvmfPkg/VirtioNetDxe/ComponentName.c"
             file_VirtioSerial="$(pwd)/ovmf/OvmfPkg/VirtioSerialDxe/VirtioSerial.c"
         file_VirtioSerialPort="$(pwd)/ovmf/OvmfPkg/VirtioSerialDxe/VirtioSerialPort.c"
      file_AuthServiceInternal="$(pwd)/ovmf/SecurityPkg/Library/AuthVariableLib/AuthServiceInternal.h"
                 file_ShellPkg="$(pwd)/ovmf/ShellPkg/ShellPkg.dec"

if [[ -f "$file_SMPHD_ComponentName" ]]; then rm "$file_SMPHD_ComponentName"; fi
if [[ -f "$file_EmmcDxe_ComponentName" ]]; then rm "$file_EmmcDxe_ComponentName"; fi
if [[ -f "$file_SdDxe_ComponentName" ]]; then rm "$file_SdDxe_ComponentName"; fi
if [[ -f "$file_MdeModulePkg" ]]; then rm "$file_MdeModulePkg"; fi
if [[ -f "$file_OvmfPkgX64_dsc" ]]; then rm "$file_OvmfPkgX64_dsc"; fi
if [[ -f "$file_OvmfPkgX64_fdf" ]]; then rm "$file_OvmfPkgX64_fdf"; fi
if [[ -f "$file_Dsdt" ]]; then rm "$file_Dsdt"; fi
if [[ -f "$file_Facp" ]]; then rm "$file_Facp"; fi
if [[ -f "$file_Hpet" ]]; then rm "$file_Hpet"; fi
if [[ -f "$file_Madt" ]]; then rm "$file_Madt"; fi
if [[ -f "$file_Mcfg" ]]; then rm "$file_Mcfg"; fi
if [[ -f "$file_AcpiTables_Platform" ]]; then rm "$file_AcpiTables_Platform"; fi
if [[ -f "$file_Spcr" ]]; then rm "$file_Spcr"; fi
if [[ -f "$file_BhyveDefines" ]]; then rm "$file_BhyveDefines"; fi
if [[ -f "$file_VbeShim" ]]; then rm "$file_VbeShim"; fi
if [[ -f "$file_BhyveX64" ]]; then rm "$file_BhyveX64"; fi
if [[ -f "$file_BhyveSmbiosPlatformDxe" ]]; then rm "$file_BhyveSmbiosPlatformDxe"; fi
if [[ -f "$file_OvmfOptHwComponents" ]]; then rm "$file_OvmfOptHwComponents"; fi
if [[ -f "$file_NetworkComponents" ]]; then rm "$file_NetworkComponents"; fi
if [[ -f "$file_UsbComponents" ]]; then rm "$file_UsbComponents"; fi
if [[ -f "$file_OvmfPkgDefines" ]]; then rm "$file_OvmfPkgDefines"; fi
if [[ -f "$file_Q35MchIch9" ]]; then rm "$file_Q35MchIch9"; fi
if [[ -f "$file_QemuPciBridgeCapabilities" ]]; then rm "$file_QemuPciBridgeCapabilities"; fi
if [[ -f "$file_PBML_BdsPlatform" ]]; then rm "$file_PBML_BdsPlatform"; fi
if [[ -f "$header_PBML_BdsPlatform" ]]; then rm "$header_PBML_BdsPlatform"; fi
if [[ -f "$file_PBMLB_BdsPlatform" ]]; then rm "$file_PBMLB_BdsPlatform"; fi
if [[ -f "$header_PBMLB_BdsPlatform" ]]; then rm "$header_PBMLB_BdsPlatform"; fi
if [[ -f "$file_MemDetect" ]]; then rm "$file_MemDetect"; fi
if [[ -f "$file_PIL_Platform" ]]; then rm "$file_PIL_Platform"; fi
if [[ -f "$file_PxeBcPcd" ]]; then rm "$file_PxeBcPcd"; fi
if [[ -f "$file_QemuBootOrderLib" ]]; then rm "$file_QemuBootOrderLib"; fi
if [[ -f "$file_QemuFwCfgCacheInit" ]]; then rm "$file_QemuFwCfgCacheInit"; fi
if [[ -f "$file_QemuFwCfgDxe" ]]; then rm "$file_QemuFwCfgDxe"; fi
if [[ -f "$file_QemuFwCfgMmioDxe" ]]; then rm "$file_QemuFwCfgMmioDxe"; fi
if [[ -f "$file_QemuFwCfgMmioPei" ]]; then rm "$file_QemuFwCfgMmioPei"; fi
if [[ -f "$file_QemuFwCfgPei" ]]; then rm "$file_QemuFwCfgPei"; fi
if [[ -f "$file_QemuFwCfgSec" ]]; then rm "$file_QemuFwCfgSec"; fi
if [[ -f "$file_X86QemuLoadImageLib" ]]; then rm "$file_X86QemuLoadImageLib"; fi
if [[ -f "$file_PlatformId" ]]; then rm "$file_PlatformId"; fi
if [[ -f "$file_FwBlockService" ]]; then rm "$file_FwBlockService"; fi
if [[ -f "$file_QemuFlash" ]]; then rm "$file_QemuFlash"; fi
if [[ -f "$file_QVD_ComponentName" ]]; then rm "$file_QVD_ComponentName"; fi
if [[ -f "$file_Driver" ]]; then rm "$file_Driver"; fi
if [[ -f "$file_SmbiosPlatformDxe" ]]; then rm "$file_SmbiosPlatformDxe"; fi
if [[ -f "$file_VND_ComponentName" ]]; then rm "$file_VND_ComponentName"; fi
if [[ -f "$file_VirtioSerial" ]]; then rm "$file_VirtioSerial"; fi
if [[ -f "$file_VirtioSerialPort" ]]; then rm "$file_VirtioSerialPort"; fi
if [[ -f "$file_AuthServiceInternal" ]]; then rm "$file_AuthServiceInternal"; fi
if [[ -f "$file_ShellPkg" ]]; then rm "$file_ShellPkg"; fi
mkdir -p ovmf
cp -fr ovmfbackup/. ovmf
cp -fr splash.bmp ovmf/MdeModulePkg/Logo/Logo.bmp
cp -fr /sys/firmware/acpi/bgrt/image ovmf/MdeModulePkg/Logo/Logo.bmp

echo "  $file_SMPHD_ComponentName"
get_new_string_57
Edkii="$prefix$suffix"
echo "Edkii                                             -> $Edkii"
sed -i "$file_SMPHD_ComponentName" -Ee "s/Edkii/$Edkii/g"

echo "  $file_EmmcDxe_ComponentName"
echo "Edkii                                             -> $Edkii"
sed -i "$file_EmmcDxe_ComponentName" -Ee "s/Edkii/$Edkii/g"

echo "  $file_SdDxe_ComponentName"
echo "Edkii                                             -> $Edkii"
sed -i "$file_SdDxe_ComponentName" -Ee "s/Edkii/$Edkii/g"

echo "  $file_MdeModulePkg"
echo "\"EDK II\"                                          -> \"American Megatrends Inc.\""
echo "\"INTEL \"                                          -> \"ALASKA\""
echo "0x20202020324B4445                                -> 0x20202049204D2041" #"    2KDE","   I M A"
sed -i "$file_MdeModulePkg" -Ee "s/\"EDK II\"/\"American Megatrends Inc.\"/"
sed -i "$file_MdeModulePkg" -Ee "s/\"INTEL \"/\"ALASKA\"/"
sed -i "$file_MdeModulePkg" -Ee "s/0x20202020324B4445/0x20202049204D2041/"

echo "  $file_OvmfPkgX64_dsc"
echo "OvmfPkg/VirtioFsDxe/VirtioFsDxe.inf               ->"
sed -i "$file_OvmfPkgX64_dsc" -e  '/VirtioFsDxe/{d;}'

echo "  $file_OvmfPkgX64_fdf"
echo "INF  OvmfPkg/VirtioFsDxe/VirtioFsDxe.inf          ->"
sed -i "$file_OvmfPkgX64_fdf" -e  '/VirtioFsDxe/{d;}'

echo "  $file_Dsdt"
echo "\"BHYVE\"                                           -> \"ALASKA\""
echo "\"BVDSDT\"                                          -> \"A M I   \""
sed -i "$file_Dsdt" -Ee "s/\"BHYVE\"/\"ALASKA\"/"
sed -i "$file_Dsdt" -Ee "s/\"BVDSDT\"/\"A M I   \"/"
IFS=':'
cpu_vendor=( $(cat /proc/cpuinfo | grep 'vendor_id' | uniq) )
cpu_vendor="${cpu_vendor[1]}"
if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "Name (_ADR, 0x001F0000                            -> Name (_ADR, 0x00140003"
  sed -i "$file_Dsdt" -Ee "s/Name \(_ADR, 0x001F0000/Name (_ADR, 0x00140003/"
fi

echo "  $file_Facp"
echo "'B','V','F','A','C','P',' ',' '                   -> 'A',' ','M',' ','I',' ',' ',' '"
sed -i "$file_Facp" -Ee "s/'B','V','F','A','C','P',' ',' '/'A',' ','M',' ','I',' ',' ',' '/"

echo "  $file_Hpet"
echo "'B','V','H','P','E','T',' ',' '                   -> 'A',' ','M',' ','I',' ',' ',' '"
sed -i "$file_Hpet" -Ee "s/'B','V','H','P','E','T',' ',' '/'A',' ','M',' ','I',' ',' ',' '/"

echo "  $file_Madt"
echo "'B','V','M','A','D','T',' ',' '                   -> 'A',' ','M',' ','I',' ',' ',' '"
sed -i "$file_Madt" -Ee "s/'B','V','M','A','D','T',' ',' '/'A',' ','M',' ','I',' ',' ',' '/"

echo "  $file_Mcfg"
echo "'B','V','M','C','F','G',' ',' '                   -> 'A',' ','M',' ','I',' ',' ',' '"
sed -i "$file_Mcfg" -Ee "s/'B','V','M','C','F','G',' ',' '/'A',' ','M',' ','I',' ',' ',' '/"

echo "  $file_AcpiTables_Platform"
echo "'B','H','Y','V','E',' '                           -> 'A','L','A','S','K','A'"
echo "'B','H','Y','V'                                   -> 'A','M','I',' '"
sed -i "$file_AcpiTables_Platform" -Ee "s/'B','H','Y','V','E',' '/'A','L','A','S','K','A'/"
sed -i "$file_AcpiTables_Platform" -Ee "s/'B','H','Y','V'/'A','M','I',' '/"

echo "  $file_Spcr"
echo "'B','V','S','P','C','R',' ',' '                   -> 'A',' ','M',' ','I',' ',' ',' '"
sed -i "$file_Spcr" -Ee "s/'B','V','S','P','C','R',' ',' '/'A',' ','M',' ','I',' ',' ',' '/"

echo "  $file_BhyveDefines"
echo "0x800000                                          -> 0x820000"
sed -i "$file_BhyveDefines" -Ee "s/0x800000/0x820000/"

echo "  $file_VbeShim"
get_new_string_4
echo "\"VESA\"                                            -> \"$new_string\""
sed -i "$file_VbeShim" -Ee "s/\"VESA\"/\"$new_string\"/"
get_new_string_4
echo "\"FBSD\"                                            -> \"$new_string\""
sed -i "$file_VbeShim" -e  '/OemNameAddress/{n;d;}'
sed -i "$file_VbeShim" -Ee "/OemNameAddress/a\  CopyMem (Ptr, \"$new_string\", 5);"
#get_new_string_4
echo "\"FBSD\"                                            -> \"$new_string\""
sed -i "$file_VbeShim" -e  '/VendorNameAddress/{n;d;}'
sed -i "$file_VbeShim" -Ee "/VendorNameAddress/a\  CopyMem (Ptr, \"$new_string\", 5);"

echo "  $file_BhyveX64"
echo "\"BHYVE\"                                           -> \"ALASKA\""
sed -i "$file_BhyveX64" -Ee "s/\"BHYVE\"/\"ALASKA\"/"

echo "  $file_BhyveSmbiosPlatformDxe"
version_major="$(shuf -i 1-9 -n 1)"
version_minor="$(shuf -i 11-99 -n 1)"
day="$(get_random_element "${numbers[@]}")"
month="$(get_random_element "${numbers[@]}")"
year="$(shuf -i 2015-2025 -n 1)"
echo "\"EFI Development Kit II / OVMF\\0\"                           -> \"American Megatrends Inc.\\0\""
echo "\"0.0.0\\0\"                                                   -> \"$version_major$version_minor\\0\""
echo "\"02/06/2015\\0\"                                              -> \"$day/$month/$year\\0\""
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/\"EFI Development Kit II \/ OVMF\\\\0\"/\"American Megatrends Inc.\\\\0\"/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/\"0.0.0\\\\0\"/\"$version_major$version_minor\\\\0\"/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/\"02\/06\/2015\\\\0\"/\"$day\/$month\/$year\\\\0\"/"
echo "0xE800, // UINT16                    BiosSegment            -> 0xE000, // UINT16                    BiosSegment"
echo "0,      // UINT8                     BiosSize               -> 0xFF,   // UINT8                     BiosSize"
echo "1,   // BiosCharacteristicsNotSupported                     -> 0,   // BiosCharacteristicsNotSupported"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/0xE800, \/\/ UINT16                    BiosSegment/0xE000, \/\/ UINT16                    BiosSegment/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/0,      \/\/ UINT8                     BiosSize/0xFF,   \/\/ UINT8                     BiosSize/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/1,   \/\/ BiosCharacteristicsNotSupported/0,   \/\/ BiosCharacteristicsNotSupported/"
echo "           // Remaining BiosCharacteristics bits left unset :60"
echo "           v v v v v v v v v v v v v v v v v v v v v v v v v v"
echo "           0    // ReservedForVendor                        :32"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "/           \/\/ Remaining BiosCharacteristics bits left unset :60/a\      0,   // IsaIsSupported                                :1\n\
      0,   // McaIsSupported                                :1\n\
      0,   // EisaIsSupported                               :1\n\
      1,   // PciIsSupported                                :1\n\
      0,   // PcmciaIsSupported                             :1\n\
      0,   // PlugAndPlayIsSupported                        :1\n\
      0,   // ApmIsSupported                                :1\n\
      1,   // BiosIsUpgradable                              :1\n\
      1,   // BiosShadowingAllowed                          :1\n\
      0,   // VlVesaIsSupported                             :1\n\
      0,   // EscdSupportIsAvailable                        :1\n\
      1,   // BootFromCdIsSupported                         :1\n\
      1,   // SelectableBootIsSupported                     :1\n\
      0,   // RomBiosIsSocketed                             :1\n\
      0,   // BootFromPcmciaIsSupported                     :1\n\
      1,   // EDDSpecificationIsSupported                   :1\n\
      0,   // JapaneseNecFloppyIsSupported                  :1\n\
      0,   // JapaneseToshibaFloppyIsSupported              :1\n\
      0,   // Floppy525_360IsSupported                      :1\n\
      0,   // Floppy525_12IsSupported                       :1\n\
      0,   // Floppy35_720IsSupported                       :1\n\
      0,   // Floppy35_288IsSupported                       :1\n\
      0,   // PrintScreenIsSupported                        :1\n\
      0,   // Keyboard8042IsSupported                       :1\n\
      1,   // SerialIsSupported                             :1\n\
      1,   // PrinterIsSupported                            :1\n\
      0,   // CgaMonoIsSupported                            :1\n\
      0,   // NecPc98                                       :1\n\
0x400013   // ReservedForVendor                             :32"
echo "0,   // BiosReserved                                        -> 0x03, // BiosReserved"
echo "0x1C // SystemReserved                                      -> 0x0D // SystemReserved"
echo "0,     // UINT8                     SystemBiosMajorRelease  -> $version_major,     // UINT8                     SystemBiosMajorRelease"
echo "0,     // UINT8                     SystemBiosMinorRelease  -> $version_minor,    // UINT8                     SystemBiosMinorRelease"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/0,   \/\/ BiosReserved/0x03, \/\/ BiosReserved/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/0x1C \/\/ SystemReserved/0x0D \/\/ SystemReserved/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/0,     \/\/ UINT8                     SystemBiosMajorRelease/$version_major,     \/\/ UINT8                     SystemBiosMajorRelease/"
sed -i "$file_BhyveSmbiosPlatformDxe" -Ee "s/0,     \/\/ UINT8                     SystemBiosMinorRelease/$version_minor,    \/\/ UINT8                     SystemBiosMinorRelease/"

echo "  $file_OvmfOptHwComponents"
get_new_string_57
org_tianocore="$suffix"
echo "org.tianocore/                                    -> $org_tianocore/"
sed -i "$file_OvmfOptHwComponents" -Ee "s/org.tianocore\//$org_tianocore\//"

echo "  $file_NetworkComponents"
get_new_string_57
Virtio="$prefix$suffix"
echo "org.tianocore/                                    -> $org_tianocore/"
echo "VirtioNetSupport                                  -> ${Virtio}NetSupport/"
sed -i "$file_NetworkComponents" -Ee "s/org.tianocore\//$org_tianocore\//g"
sed -i "$file_NetworkComponents" -Ee "s/VirtioNetSupport/${Virtio}NetSupport/"

echo "  $file_UsbComponents"
echo "org.tianocore/                                    -> $org_tianocore/"
sed -i "$file_UsbComponents" -Ee "s/org.tianocore\//$org_tianocore\//"

echo "  $file_OvmfPkgDefines"
echo "0x800000                                          -> 0x820000"
sed -i "$file_OvmfPkgDefines" -Ee "s/0x800000/0x820000/"

echo "  $file_Q35MchIch9"
if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "INTEL_Q35_MCH_DEVICE_ID  0x29C0                   -> INTEL_Q35_MCH_DEVICE_ID  0x$edk2bridge_1022"
  sed -i "$file_Q35MchIch9" -Ee "s/INTEL_Q35_MCH_DEVICE_ID  0x29C0/INTEL_Q35_MCH_DEVICE_ID  0x$edk2bridge_1022/"
else
  echo "INTEL_Q35_MCH_DEVICE_ID  0x29C0                   -> INTEL_Q35_MCH_DEVICE_ID  0x$edk2bridge_8086"
  sed -i "$file_Q35MchIch9" -Ee "s/INTEL_Q35_MCH_DEVICE_ID  0x29C0/INTEL_Q35_MCH_DEVICE_ID  0x$edk2bridge_8086/"
fi
echo "ICH9_CPU_HOTPLUG_BASE  0x0CD8                     -> ICH9_CPU_HOTPLUG_BASE  0x$( printf '%X' $cpu )"
sed -i "$file_Q35MchIch9" -Ee "s/ICH9_CPU_HOTPLUG_BASE  0x0CD8/ICH9_CPU_HOTPLUG_BASE  0x$( printf '%X' $cpu )/"
if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "PCI_LIB_ADDRESS (0, 0x1f, 0                       -> PCI_LIB_ADDRESS (0, 0x14, 3"
  echo "EFI_PCI_ADDRESS (0, 0x1f, 0                       -> EFI_PCI_ADDRESS (0, 0x14, 3"
  sed -i "$file_Q35MchIch9" -Ee "s/PCI_LIB_ADDRESS \(0, 0x1f, 0/PCI_LIB_ADDRESS (0, 0x14, 3/"
  sed -i "$file_Q35MchIch9" -Ee "s/EFI_PCI_ADDRESS \(0, 0x1f, 0/EFI_PCI_ADDRESS (0, 0x14, 3/"
fi

echo "  $file_QemuPciBridgeCapabilities"
if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x1B36          -> QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x1022"
  sed -i "$file_QemuPciBridgeCapabilities" -Ee "s/QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x1B36/QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x1022/"
else
  echo "QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x1B36          -> QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x8086"
  sed -i "$file_QemuPciBridgeCapabilities" -Ee "s/QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x1B36/QEMU_PCI_BRIDGE_VENDOR_ID_REDHAT  0x8086/"
fi

echo "  $file_PBML_BdsPlatform"
echo "org.tianocore/                                    -> $org_tianocore/"
sed -i "$file_PBML_BdsPlatform" -Ee "s/org.tianocore\//$org_tianocore\//g"
if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "PCI_LIB_ADDRESS (0, 0x1f, 0                       -> PCI_LIB_ADDRESS (0, 0x14, 3"
  sed -i "$file_PBML_BdsPlatform" -Ee "s/PCI_LIB_ADDRESS \(0, 0x1f, 0/PCI_LIB_ADDRESS (0, 0x14, 3/g"
fi

if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "  $header_PBML_BdsPlatform"
  echo "PCI_DEVICE_PATH_NODE(0, 0x1f                      -> PCI_DEVICE_PATH_NODE(0, 0x14"
  sed -i "$header_PBML_BdsPlatform" -Ee "s/PCI_DEVICE_PATH_NODE\(0, 0x1f/PCI_DEVICE_PATH_NODE(0, 0x14/"
fi

if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "  $file_PBMLB_BdsPlatform"
  echo "PCI_LIB_ADDRESS (0, 0x1f, 0                       -> PCI_LIB_ADDRESS (0, 0x14, 3"
  sed -i "$file_PBMLB_BdsPlatform" -Ee "s/PCI_LIB_ADDRESS \(0, 0x1f, 0/PCI_LIB_ADDRESS (0, 0x14, 3/g"
fi

if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "  $header_PBMLB_BdsPlatform"
  echo "PCI_DEVICE_PATH_NODE(0, 0x1f                      -> PCI_DEVICE_PATH_NODE(0, 0x14"
  sed -i "$header_PBMLB_BdsPlatform" -Ee "s/PCI_DEVICE_PATH_NODE\(0, 0x1f/PCI_DEVICE_PATH_NODE(0, 0x14/"
fi

echo "  $file_MemDetect"
get_new_string_57
ovmf="$suffix"
echo "ovmf/                                             -> $ovmf/"
echo "org.tianocore/                                    -> $org_tianocore/"
sed -i "$file_MemDetect" -Ee "s/ovmf\//$ovmf\//"
sed -i "$file_MemDetect" -Ee "s/org.tianocore\//$org_tianocore\//"

echo "  $file_PIL_Platform"
echo "org.tianocore/                                    -> $org_tianocore/"
echo "return QemuFwCfgParseBool (\"opt/ovmf/             -> return QemuFwCfgParseBool (\"opt/$ovmf/"
sed -i "$file_PIL_Platform" -Ee "s/org.tianocore\//$org_tianocore\//"
sed -i "$file_PIL_Platform" -Ee "s/return QemuFwCfgParseBool \(\"opt\/ovmf\//return QemuFwCfgParseBool (\"opt\/$ovmf\//"

echo "  $file_PxeBcPcd"
echo "org.tianocore/                                    -> $org_tianocore/"
sed -i "$file_PxeBcPcd" -Ee "s/org.tianocore\//$org_tianocore\//g"

echo "  $file_QemuBootOrderLib"
get_new_string_57
echo "\"VMMBootOrder%04x\"                                -> \"${prefix}${suffix}%04x\""
sed -i "$file_QemuBootOrderLib" -Ee "s/\"VMMBootOrder%04x\"/\"${prefix}${suffix}%04x\"/"

echo "  $file_QemuFwCfgCacheInit"
echo "\"QEMU FW CFG\"                                     -> \"$fwcfg FW CFG\""
sed -i "$file_QemuFwCfgCacheInit" -Ee "s/QEMU FW CFG/$fwcfg FW CFG/"
get_new_string_57
QemuFwCfg="$prefix$suffix"
echo "\"QemuFwCfgSignature\"                              -> \"${QemuFwCfg}Signature\""
echo "\"QemuFwCfgInterfaceVersion\"                       -> \"${QemuFwCfg}InterfaceVersion\""
echo "\"QemuFwCfgFileDri\"                                -> \"${QemuFwCfg}FileDri\""
sed -i "$file_QemuFwCfgCacheInit" -Ee "s/\"QemuFwCfgSignature\"/\"${QemuFwCfg}Signature\"/"
sed -i "$file_QemuFwCfgCacheInit" -Ee "s/\"QemuFwCfgInterfaceVersion\"/\"${QemuFwCfg}InterfaceVersion\"/"
sed -i "$file_QemuFwCfgCacheInit" -Ee "s/\"QemuFwCfgFileDri\"/\"${QemuFwCfg}FileDri\"/"
echo "ovmf/                                             -> $ovmf/"
sed -i "$file_QemuFwCfgCacheInit" -Ee "s/ovmf\//$ovmf\//"

echo "  $file_QemuFwCfgDxe"
echo "'Q', 'E', 'M', 'U'                                -> '${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'"
sed -i "$file_QemuFwCfgDxe" -Ee "s/'Q', 'E', 'M', 'U'/'${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'/"

echo "  $file_QemuFwCfgMmioDxe"
echo "'Q', 'E', 'M', 'U'                                -> '${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'"
sed -i "$file_QemuFwCfgMmioDxe" -Ee "s/'Q', 'E', 'M', 'U'/'${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'/"

echo "  $file_QemuFwCfgMmioPei"
echo "'Q', 'E', 'M', 'U'                                -> '${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'"
sed -i "$file_QemuFwCfgMmioPei" -Ee "s/'Q', 'E', 'M', 'U'/'${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'/"

echo "  $file_QemuFwCfgPei"
echo "'Q', 'E', 'M', 'U'                                -> '${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'"
sed -i "$file_QemuFwCfgPei" -Ee "s/'Q', 'E', 'M', 'U'/'${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'/"

echo "  $file_QemuFwCfgSec"
echo "'Q', 'E', 'M', 'U'                                -> '${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'"
sed -i "$file_QemuFwCfgSec" -Ee "s/'Q', 'E', 'M', 'U'/'${fwcfg:0:1}', '${fwcfg:1:1}', '${fwcfg:2:1}', '${fwcfg:3:1}'/"

echo "  $file_X86QemuLoadImageLib"
echo "OVMF: Secure boot image verification failed.  Con -> UEFI: Secure boot image verification failed."
echo "OVMF: Running in confidential VM, not using insec -> UEFI: Running in confidential PC, not using insecure kernel loader."
echo "org.tianocore/                                    -> $org_tianocore/"
echo "OVMF: Fallback to insecure legacy linux kernel lo -> UEFI: Fallback to insecure kernel loader is disabled."
echo "OVMF: Using legacy linux kernel loader (insecure  -> UEFI: Using insecure kernel loader."
sed -i "$file_X86QemuLoadImageLib" -e  '/image verification failed/{n;N;d;}'
sed -i "$file_X86QemuLoadImageLib" -Ee "s/OVMF: Secure boot image verification failed.  Consider using the '-shim'/UEFI: Secure boot image verification failed./"
sed -i "$file_X86QemuLoadImageLib" -Ee "s/OVMF: Running in confidential VM, not using insecure legacy linux kernel loader./UEFI: Running in confidential PC, not using insecure kernel loader./"
sed -i "$file_X86QemuLoadImageLib" -Ee "s/org.tianocore\//$org_tianocore\//"
sed -i "$file_X86QemuLoadImageLib" -e  '/kernel loader is disabled/{n;d;}'
sed -i "$file_X86QemuLoadImageLib" -Ee "s/OVMF: Fallback to insecure legacy linux kernel loader is disabled./UEFI: Fallback to insecure kernel loader is disabled./"
sed -i "$file_X86QemuLoadImageLib" -e  '/insecure and deprecated/{n;d;}'
sed -i "$file_X86QemuLoadImageLib" -Ee "s/OVMF: Using legacy linux kernel loader \(insecure and deprecated\)./UEFI: Using insecure kernel loader./"

echo "  $file_PlatformId"
echo "org.tianocode/                                    -> $org_tianocore/"
sed -i "$file_PlatformId" -Ee "s/org.tianocode\//$org_tianocore\//"

echo "  $file_FwBlockService"
echo "QEMU flash                                        -> $fwcfg Flash"
echo "QEMU Flash                                        -> $fwcfg Flash"
sed -i "$file_FwBlockService" -Ee "s/QEMU flash/$fwcfg Flash/"
sed -i "$file_FwBlockService" -Ee "s/QEMU Flash/$fwcfg Flash/"

echo "  $file_QemuFlash"
echo "\"QEMU                                             -> \"$fwcfg"
sed -i "$file_QemuFlash" -Ee "s/\"QEMU/\"$fwcfg/"
echo "\"QemuFlashDetected                                -> \"${fwcfg}FlashDetected"
sed -i "$file_QemuFlash" -Ee "s/\"QemuFlashDetected/\"${fwcfg}FlashDetected/g"

echo "  $file_QVD_ComponentName"
echo "L\"QEMU                                            -> L\"$fwcfg"
sed -i "$file_QVD_ComponentName" -Ee "s/L\"QEMU/L\"$fwcfg/g"

echo "  $file_Driver"
echo "L\"QEMU                                            -> L\"$fwcfg"
sed -i "$file_Driver" -Ee "s/L\"QEMU/L\"$fwcfg/"
if [[ "${cpu_vendor:1}" == "AuthenticAMD" ]]; then
  echo "0x1234                                            -> 0x1022"
  echo "0x1b36                                            -> 0x1022"
  echo "0x1af4                                            -> 0x1022"
  echo "0x15ad                                            -> 0x1022"
  sed -i "$file_Driver" -Ee "s/0x1234/0x1022/"
#  sed -i "$file_Driver" -Ee "s/0x1b36/0x1022/"
  sed -i "$file_Driver" -Ee "s/0x1af4/0x1022/"
  sed -i "$file_Driver" -Ee "s/0x15ad/0x1022/"
else
  echo "0x1234                                            -> 0x8086"
  echo "0x1b36                                            -> 0x8086"
  echo "0x1af4                                            -> 0x8086"
  echo "0x15ad                                            -> 0x8086"
  sed -i "$file_Driver" -Ee "s/0x1234/0x8086/"
#  sed -i "$file_Driver" -Ee "s/0x1b36/0x8086/"
  sed -i "$file_Driver" -Ee "s/0x1af4/0x8086/"
  sed -i "$file_Driver" -Ee "s/0x15ad/0x8086/"
fi
echo "0x1111                                            -> 0x$device"
sed -i "$file_Driver" -Ee "s/0x1111/0x$device/"

echo "  $file_SmbiosPlatformDxe"
echo "0xE800, // UINT16                    BiosSegment            -> 0xE000, // UINT16                    BiosSegment"
echo "0,      // UINT8                     BiosSize               -> 0xFF,   // UINT8                     BiosSize"
echo "1,   // BiosCharacteristicsNotSupported                     -> 0,   // BiosCharacteristicsNotSupported"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/0xE800, \/\/ UINT16                    BiosSegment/0xE000, \/\/ UINT16                    BiosSegment/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/0,      \/\/ UINT8                     BiosSize/0xFF,   \/\/ UINT8                     BiosSize/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/1,   \/\/ BiosCharacteristicsNotSupported/0,   \/\/ BiosCharacteristicsNotSupported/"
echo "    // Remaining BiosCharacteristics bits left unset :60"
echo "    v v v v v v v v v v v v v v v v v v v v v v v v v v"
echo "    0    // ReservedForVendor                        :32"
sed -i "$file_SmbiosPlatformDxe" -Ee "/    \/\/ Remaining BiosCharacteristics bits left unset :60/a\    0,   // IsaIsSupported                                :1\n\
    0,   // McaIsSupported                                :1\n\
    0,   // EisaIsSupported                               :1\n\
    1,   // PciIsSupported                                :1\n\
    0,   // PcmciaIsSupported                             :1\n\
    0,   // PlugAndPlayIsSupported                        :1\n\
    0,   // ApmIsSupported                                :1\n\
    1,   // BiosIsUpgradable                              :1\n\
    1,   // BiosShadowingAllowed                          :1\n\
    0,   // VlVesaIsSupported                             :1\n\
    0,   // EscdSupportIsAvailable                        :1\n\
    1,   // BootFromCdIsSupported                         :1\n\
    1,   // SelectableBootIsSupported                     :1\n\
    0,   // RomBiosIsSocketed                             :1\n\
    0,   // BootFromPcmciaIsSupported                     :1\n\
    1,   // EDDSpecificationIsSupported                   :1\n\
    0,   // JapaneseNecFloppyIsSupported                  :1\n\
    0,   // JapaneseToshibaFloppyIsSupported              :1\n\
    0,   // Floppy525_360IsSupported                      :1\n\
    0,   // Floppy525_12IsSupported                       :1\n\
    0,   // Floppy35_720IsSupported                       :1\n\
    0,   // Floppy35_288IsSupported                       :1\n\
    0,   // PrintScreenIsSupported                        :1\n\
    0,   // Keyboard8042IsSupported                       :1\n\
    1,   // SerialIsSupported                             :1\n\
    1,   // PrinterIsSupported                            :1\n\
    0,   // CgaMonoIsSupported                            :1\n\
    0,   // NecPc98                                       :1\n\
0x400013 // ReservedForVendor                             :32"
echo "0,   // BiosReserved                                        -> 0x03, // BiosReserved"
echo "0x1C // SystemReserved                                      -> 0x0D // SystemReserved"
echo "0,     // UINT8                     SystemBiosMajorRelease  -> $version_major,     // UINT8                     SystemBiosMajorRelease"
echo "0,     // UINT8                     SystemBiosMinorRelease  -> $version_minor,    // UINT8                     SystemBiosMinorRelease"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/0,   \/\/ BiosReserved/0x03, \/\/ BiosReserved/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/0x1C \/\/ SystemReserved/0x0D \/\/ SystemReserved/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/0,     \/\/ UINT8                     SystemBiosMajorRelease/$version_major,     \/\/ UINT8                     SystemBiosMajorRelease/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/0,     \/\/ UINT8                     SystemBiosMinorRelease/$version_minor,    \/\/ UINT8                     SystemBiosMinorRelease/"
echo "VendStr = L\"unknown\";                                       -> VendStr = L\"American Megatrends Inc.\";"
echo "VersStr = L\"unknown\";                                       -> VersStr = L\"$version_major$version_minor\";"
echo "DateStr = L\"02/02/2022\";                                    -> DateStr = L\"$day/$month/$year\";"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/VendStr = L\"unknown\";/VendStr = L\"American Megatrends Inc.\";/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/VersStr = L\"unknown\";/VersStr = L\"$version_major$version_minor\";/"
sed -i "$file_SmbiosPlatformDxe" -Ee "s/DateStr = L\"02\/02\/2022\";/DateStr = L\"$day\/$month\/$year\";/"

echo "  $file_VND_ComponentName"
echo "Virtio Network                                    -> $Virtio Network"
sed -i "$file_VND_ComponentName" -Ee "s/Virtio Network/${Virtio} Network/g"

echo "  $file_VirtioSerial"
echo "VirtioSerialDriverBindingStart                    -> ${Virtio}SerialDriverBindingStart"
sed -i "$file_VirtioSerial" -Ee "s/VirtioSerialDriverBindingStart/${Virtio}SerialDriverBindingStart/g"

echo "  $file_VirtioSerialPort"
echo "VirtioSerialIoInit                                -> ${Virtio}SerialIoInit"
sed -i "$file_VirtioSerialPort" -Ee "s/VirtioSerialIoInit/${Virtio}SerialIoInit/g"

echo "  $file_AuthServiceInternal"
get_new_string_57
echo "L\"certdb\"                                         -> L\"db${prefix}${suffix}\""
sed -i "$file_AuthServiceInternal" -Ee "s/L\"certdb\"/L\"db${prefix}${suffix}\"/"
echo "L\"certdbv\"                                        -> L\"dbv${prefix}${suffix}\""
sed -i "$file_AuthServiceInternal" -Ee "s/L\"certdbv\"/L\"dbv${prefix}${suffix}\"/"

echo "  $file_ShellPkg"
echo "\"EDK II\"                                          -> \"American Megatrends Inc.\""
sed -i "$file_ShellPkg" -Ee "s/\"EDK II\"/\"American Megatrends Inc.\"/"

read -p $'Continue? [y/\e[1mN\e[0m]> ' -n 1 -r
if [[ $REPLY =~ ^[Yy]$ ]]; then
  echo ""
else
  echo ""
  exit 0
fi


cd ovmf
export WORKSPACE="$(pwd)"
export EDK_TOOLS_PATH="${WORKSPACE}/BaseTools"
export CONF_PATH="${WORKSPACE}/Conf"

build_firmware() {
  echo "Building BaseTools (EDK II build tools)..."
  make -C BaseTools; source edksetup.sh
  echo "Compiling OVMF with Secure Boot and TPM support..."
  build \
    -D SECURE_BOOT_ENABLE \
    -D SMM_REQUIRE -D TPM1_ENABLE -D TPM2_ENABLE \
    -a X64 -p OvmfPkg/OvmfPkgX64.dsc \
    -b RELEASE -t GCC -n 0 \
    -s -q
}

if [[ -f "$VARS_DEST" ]]; then
  echo -e "${EDK2_DEST}/\e[1m${VARS_FILE}\e[0m found."
  read -p $'Rebuild? [y/\e[1mN\e[0m]> ' -n 1 -r
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    build_firmware
  else
    echo ""
  fi
else
  build_firmware
fi

sudo mkdir -p "$EDK2_DEST"
qemu-img convert -f raw -O qcow2 Build/OvmfX64/RELEASE_GCC/FV/OVMF_CODE.fd $CODE_DEST
qemu-img convert -f raw -O qcow2 Build/OvmfX64/RELEASE_GCC/FV/OVMF_VARS.fd $VARS_DEST
echo "$CODE_DEST"
echo "$VARS_DEST"

read -p $'Set EFI variables? [\e[1mY\e[0m/n]> ' -n 1 -r
if [[ $REPLY =~ ^[Nn]$ ]]; then
  echo ""
  cp -f "$VARS_DEST" "$VARS_DEST_2"
  echo "$VARS_DEST_2"
  exit 0
else
  echo ""
fi


cd "$SCRIPT_DIR"
WORK_DIR="$(pwd)/work"
mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

TEMP_JSON="temp.json"
DEFAULTS_JSON="defaults.json"
EFIVARS_DIR="/sys/firmware/efi/efivars"
VARS_LIST=("db" "dbx" "KEK" "PK" "dbDefault" "dbxDefault" "KEKDefault" "PKDefault")
declare -A GUIDS_LIST=(
          ["db"]="d719b2cb-3d3a-4596-a3bc-dad00e67656f"
         ["dbx"]="d719b2cb-3d3a-4596-a3bc-dad00e67656f"
         ["KEK"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
          ["PK"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
   ["dbDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
  ["dbxDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
  ["KEKDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
   ["PKDefault"]="8be4df61-93ca-11d2-aa0d-00e098032b8c"
)

{
  printf '%s\n' '{'
  printf '%s\n' '    "version": 2,'
  printf '%s\n' '    "variables": ['
  sep=""
  if [[ -d "$EFIVARS_DIR" ]]; then
    for var in "${VARS_LIST[@]}"; do
      guid="${GUIDS_LIST[$var]}"
      filepath="$EFIVARS_DIR/${var}-${guid}"
      if [[ -f "$filepath" ]]; then
        raw_data=$(sudo hexdump -v -e '1/1 "%.2x"' "$filepath" 2>/dev/null) || raw_data=""
        if [[ ${#raw_data} -ge 8 ]]; then
          attr_hex="${raw_data:6:2}${raw_data:4:2}${raw_data:2:2}${raw_data:0:2}"
          if [[ "$attr_hex" =~ ^[0-9a-fA-F]+$ ]]; then
            attr=$((16#$attr_hex))
          else
            attr=0
          fi
          data_hex="${raw_data:8}"
# Build JSON
          printf '%s\n' "        $sep{"
          printf '            "name": "%s",\n' "$var"
          printf '            "guid": "%s",\n' "$guid"
          printf '            "attr": %d,\n' "$attr"
          printf '            "data": "%s"\n' "$data_hex"
          printf '%s\n' '        }'
          sep=","
        fi
      fi
    done
  fi
  printf '%s\n' '    ]'
  printf '%s\n' '}'
} > "$TEMP_JSON"

if [[ -f "$DEFAULTS_JSON" ]]; then
  read -p $'Renew EFI variables? [y/\e[1mN\e[0m]> ' -n 1 -r
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    cp -f "$TEMP_JSON" "$DEFAULTS_JSON"
    echo "$TEMP_JSON"
  else
    echo ""
    echo "$DEFAULTS_JSON"
  fi
else
  cp -f "$TEMP_JSON" "$DEFAULTS_JSON"
  echo "$TEMP_JSON"
fi

virt-fw-vars --input "$VARS_DEST" --output "$VARS_DEST_2" \
  --set-false CustomMode \
  --set-false SecureBootEnable \
  --set-json "$DEFAULTS_JSON"

cp -f /usr/share/qemu/firmware/?0-edk2-ovmf-4m-qcow2-x64-sb-enrolled.json "/usr/share/qemu/firmware/10-edk2-ovmf-4m-qcow2-x64-fedk.json"
sed -i "/usr/share/qemu/firmware/10-edk2-ovmf-4m-qcow2-x64-fedk.json" -Ee "s/.secboot./.patched./"
