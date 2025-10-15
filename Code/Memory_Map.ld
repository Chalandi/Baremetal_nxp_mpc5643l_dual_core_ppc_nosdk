/******************************************************************************************
  Filename    : Memory_Map.ld
  
  Core        : PowerPC e200
  
  MCU         : MCP5643L
    
  Author      : Chalandi Amine
 
  Owner       : Chalandi Amine
  
  Date        : 15.10.2025
  
  Description : Linker description file for NXP MCP5643L
  
******************************************************************************************/

/******************************************************************************************
 ELF Entrypoint
******************************************************************************************/
ENTRY(_start)

/******************************************************************************************
 Globals
******************************************************************************************/
__STACK_SIZE_CORE0 = 1K;
__STACK_SIZE_CORE1 = 1K;

/******************************************************************************************
 Memory configuration
******************************************************************************************/

MEMORY
{
  BOOT(rx)  : ORIGIN = 0x00000000, LENGTH = 4K
  FLASH(rx) : ORIGIN = 0x00001000, LENGTH = 1M - 4K
  RAM(rwx)  : ORIGIN = 0x40000000, LENGTH = 128K
}

/******************************************************************************************
 Sections definition
******************************************************************************************/
SECTIONS
{
  /* boot sector */
  .boot : ALIGN(4)
  {
    *(.boot_signature)
    *(.boot)
    *(.vector)
  } > BOOT
  
  /* Program code */
  .program : ALIGN(4)
  {
    PROVIDE(__CODE_BASE_ADDRESS = .);
    PROVIDE(__INTVECT_BASE_ADDRESS = .);
    *(.intvect_c0)
    *(.intvect_c1)
    KEEP(*(.intvect_c0))
    KEEP(*(.intvect_c1))
    *(.text)
    *(.text*)
  } > FLASH

  /* Read-only data (.rodata) */
  .rodata : ALIGN(4)
  {
    PROVIDE(__RODATA_BASE_ADDRESS = .);
    *(.rodata)
  } > FLASH

 /* Section for constructors */
  .ctors : ALIGN(4)
  {
    PROVIDE(__CPPCTOR_LIST__ = .);
    KEEP (*(SORT(.ctors.*)))
    KEEP (*(.ctors))
    KEEP (*(SORT(.init_array.*)))
    KEEP (*(.init_array))
    LONG(-1) ;
    PROVIDE(__CPPCTOR_END__ = .);
    . = ALIGN(4);
  }  > FLASH


  /* Section for destructors */
  .dtors : ALIGN(4)
  {
    PROVIDE(__CPPDTOR_LIST__ = .);
    KEEP (*(SORT(.dtors.*)))
    KEEP (*(.dtors))
    KEEP (*(SORT(.fini_array.*)))
    KEEP (*(.fini_array))
    LONG(-1) ;
    PROVIDE(__CPPDTOR_END__ = .);
    . = ALIGN(4);
  } > FLASH

  /* Runtime clear table */
  .clear_sec : ALIGN(4)
  {
    PROVIDE(__RUNTIME_CLEAR_TABLE = .) ;
    LONG(0 + ADDR(.bss));   LONG(SIZEOF(.bss));
    LONG(-1);                 LONG(-1);
    . = ALIGN(4);
  } > FLASH

  /* Runtime copy table */
  .copy_sec : ALIGN(4)
  {
    PROVIDE(__RUNTIME_COPY_TABLE = .) ;
    LONG(LOADADDR(.data));  LONG(0 + ADDR(.data));  LONG(SIZEOF(.data));
    LONG(-1);                 LONG(-1);                  LONG(-1);
    . = ALIGN(4);
  } > FLASH

  /* The ROM-to-RAM initialized data section */
  .data :  ALIGN(4)
  {
    PROVIDE(__RAM_START = .) ;
    PROVIDE(__DATA_BASE_ADDRESS = .);
    *(.data)
    *(.data*)
  } > RAM  AT>FLASH

  /* The uninitialized (zero-cleared) bss section */
  .bss : ALIGN(4)
  {
    PROVIDE(__BSS_BASE_ADDRESS = .);
    *(.bss)
    *(.bss*)
  } > RAM

  /* stack definition */
  .stack_core0 :
  {
    PROVIDE(__CORE0_STACK_BOTTOM = .) ;
    . = ALIGN(MAX(__STACK_SIZE_CORE0 , .), 8);
    PROVIDE(__CORE0_STACK_TOP = .) ;
  } > RAM

  .stack_core1 :
  {
    PROVIDE(__CORE1_STACK_BOTTOM = .) ;
    . = ALIGN(MAX(__STACK_SIZE_CORE1 , .), 8);
    PROVIDE(__CORE1_STACK_TOP = .) ;
  } > RAM

  PROVIDE(__RAM_END = .) ;

  __RAM_SIZE = __RAM_END - __RAM_START;
  __RAM_SIZE_IN_WORD = ((__RAM_SIZE + 3) & 0xFFFFFFFC) / 4;
}