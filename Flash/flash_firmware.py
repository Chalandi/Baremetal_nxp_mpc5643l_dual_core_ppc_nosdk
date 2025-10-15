#########################################################################################################
#  Filename    : flash_firmware.py
#
#  Author      : Chalandi Amine
# 
#  Owner       : Chalandi Amine
#  
#  Date        : 15.10.2025
#  
#  Description : Script used to flash .hex file to MPC5643L using the PE micro tool (cw_cprogppcnexus)
#  
#########################################################################################################
import subprocess
import os
import sys

ERROR_MESSAGES = {
    0: "Program completed with no errors.",
    1: "Cancelled by user.",
    2: "Error reading S record file.",
    3: "Verify error.",
    4: "Verify cancelled by user.",
    5: "S record file is not selected.",
    6: "Starting address is not in module.",
    7: "Ending address is not in module or is less than starting address.",
    8: "Unable to open file for uploading.",
    9: "File write error during upload.",
    10: "Upload cancelled by user.",
    11: "Error opening .PCP file.",
    12: "Error reading .PCP file.",
    13: "Device did not initialize.",
    14: "Error loading .PCP file.",
    15: "Error enabling module just selected.",
    16: "Specified S record file not found.",
    17: "Insufficient buffer space specified by .PCP to hold a file S-record.",
    18: "Error during programming.",
    19: "Start address does not point into module.",
    20: "Error during last byte programming.",
    21: "Programming address no longer in module.",
    22: "Start address is not on an aligned word boundary.",
    23: "Error during last word programming.",
    24: "Module could not be erased.",
    25: "Module word not erased.",
    26: "Selected .PCP file does not implement byte checking.",
    27: "Module byte not erased.",
    28: "Word erase starting address must be even.",
    29: "Word erase ending address must be even.",
    30: "User parameter is not in the range.",
    31: "Error during .PCP specified function.",
    32: "Specified port is not available or error opening port.",
    33: "Command is inactive for this .PCP file.",
    34: "Cannot enter background mode. Check connections.",
    35: "Not able to access processor. Try a software reset.",
    36: "Invalid .PCP file.",
    37: "Not able to access processor RAM. Try a software reset.",
    38: "Initialization cancelled by user.",
    39: "Error converting hexadecimal command number.",
    40: "Configuration file not specified and file prog.cfg does not exist.",
    41: ".PCP file does not exist.",
    42: "Error in io_delay number on command line.",
    43: "Invalid command line parameter.",
    44: "Error specifying decimal delay in milliseconds.",
    47: "Error in script file.",
    49: "Cable not detected",
    50: "S-Record file does not contain valid data.",
    51: "Checksum Verification failure - S-record data does not match MCU memory.",
    52: "Sorting must be enabled to verify flash checksum.",
    53: "S-Records not all in range of module. (see \"v\" command line parameter)",
    54: "Error detected in settings on command line for port/interface",
    60: "Error calculating device CRC value",
    61: "Error - Device CRC does not match value given",
    70: "Error - CPROG is already running",
    71: "Error - Must specify both the INTERFACE and PORT on the command line",
    72: "The selected target processor is not supported by the current hardware interface"
}

def show_error(result):
    msg = ERROR_MESSAGES.get(result, f"Unknown error code: {result}")
    print(f"{result} - {msg}")

def main():
    print("Flashing in progress ...")
    # Build paths
    script_dir = os.path.dirname(os.path.abspath(__file__))
    base_dir = os.path.abspath(os.path.join(script_dir, ".."))
    pemicro_tool = os.path.join(base_dir, "Tools", "pemicro", "cw_cprogppcnexus")
    flash_cfg = os.path.join(base_dir, "Flash", "flash.cfg")
    param1 = os.path.join(base_dir, "Output", "baremetal_mpc5643l_dual_core_nosdk.hex")
    param2 = os.path.join(base_dir, "Tools", "pemicro", "Algorithms", "NXP_MPC5643L_1x32x256k_cflash.pcp")

    cmd = [
        pemicro_tool,
        flash_cfg,
        "INTERFACE=USBMULTILINK",
        "PORT=USB1",
        f"/PARAM1={param1}",
        "hideapp",
        f"/PARAM2={param2}"
    ]

    try:
        result = subprocess.run(cmd, capture_output=True)
        exit_code = result.returncode

        if exit_code == 0:
            print("Flashing succeeded.")
            print("Please reset the target to run the flashed binary")
            sys.exit(0)
        else:
            print(f"ERROR: Flashing failed with code {exit_code}.")
            show_error(exit_code)
            sys.exit(exit_code)
    except Exception as e:
        print(f"Exception occurred: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()