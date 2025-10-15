/***************************************************************************************
   Filename    : boot.s
   
   Core        : PowerPC e200z4
   
   Author      : Chalandi Amine
  
   Owner       : Chalandi Amine
   
   Date        : 15.10.2025
   
   Description : boot code for PowerPC e200z4
   
***************************************************************************************/

.set TCR,     340
.set DEC,      22
.set DECAR,    54
.set TSR,     336
.set PIR,     286
.set TBL,     284
.set TBU,     285
.set HID0,   1008
.set BUCSR,  1013
.set L1CSR1, 1011
.set L1FINV1, 959
.set IVPR,     63
.set IVOR0,   400
.set IVOR1,   401
.set IVOR2,   402
.set IVOR3,   403
.set IVOR4,   404
.set IVOR5,   405
.set IVOR6,   406
.set IVOR7,   407
.set IVOR8,   408
.set IVOR9,   409
.set IVOR10,  410
.set IVOR11,  411
.set IVOR12,  412
.set IVOR13,  413
.set IVOR14,  414
.set IVOR15,  415
.set IVOR32,  528
.set IVOR33,  529
.set IVOR34,  530

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .boot_signature,"ax"
.type _boot_signature, @function
.align 2
.globl _boot_signature

_boot_signature:
       .long 0x005A0000
       .long _start

.size _boot_signature, .-_boot_signature

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .boot,"ax"
.type _start, @function
.align 2
.globl _start

_start:
       /* clear GPRs */
       lis r0 , 0
       lis r2 , 0
       lis r3 , 0
       lis r4 , 0
       lis r5 , 0
       lis r6 , 0
       lis r7 , 0
       lis r8 , 0
       lis r9 , 0
       lis r10, 0
       lis r11, 0
       lis r12, 0
       lis r13, 0
       lis r14, 0
       lis r15, 0
       lis r16, 0
       lis r17, 0
       lis r18, 0
       lis r19, 0
       lis r20, 0
       lis r21, 0
       lis r22, 0
       lis r23, 0
       lis r24, 0
       lis r25, 0
       lis r26, 0
       lis r27, 0
       lis r28, 0
       lis r29, 0
       lis r30, 0
       lis r31, 0
       mtlr r0
       mtcr r0
       mtctr r0
       mtxer r0

       /* configure the MMU to access the full device's memory space (Flash, RAM and Peripherals) */
       bl mmu_init

       /* disable the watchdog timer asap to avoid resets */
       bl disable_watchdog_timer_swt

       /* invalidate the branch target buffer and enable branch prediction */
       li r7, 0x201
       mtspr BUCSR, r7
       isync

       /* invalidate the cache */
       msync
       mfspr r7, L1CSR1
       ori r7, r7, 2
       mtspr L1CSR1, r7
       isync

       /* wait till the cache is invalidated */
.L_cache_invalidation_busy_in_progress:
       msync
       mfspr r7, L1CSR1
       andi. r6, r7, 2
       bne .L_cache_invalidation_busy_in_progress

       /* enable instruction cache and configure it as 4-way set-associative */
       msync
       mfspr r7, L1CSR1
       ori r7, r7, 0x11
       mtspr L1CSR1, r7
       isync

       /* enable Signal processing engine (DSP and FPU) */
       mfmsr r5
       lis r6, 0x0200
       or r5, r5, r6
       mtmsr r5
       isync

       /* configure and start the TimeBase timer */
       li r0, 0
       mtspr TBL, r0
       mtspr TBU, r0
       mfspr r0, HID0
       ori r0, r0, 1<<14
       isync
       mtspr HID0, r0
       isync

       /* setup the interrupt vector table */
       lis r7, _InterruptVectorTable@h
       mtspr IVPR, r7
       li r7, _InterruptVectorTable@l
       addi r7, r7, 0x10
       mtspr IVOR0, r7
       addi r7, r7, 0x10
       mtspr IVOR1, r7
       addi r7, r7, 0x10
       mtspr IVOR2, r7
       addi r7, r7, 0x10
       mtspr IVOR3, r7
       addi r7, r7, 0x10
       mtspr IVOR4, r7
       addi r7, r7, 0x10
       mtspr IVOR5, r7
       addi r7, r7, 0x10
       mtspr IVOR6, r7
       addi r7, r7, 0x10
       mtspr IVOR7, r7
       addi r7, r7, 0x10
       mtspr IVOR8, r7
       addi r7, r7, 0x10
       mtspr IVOR9, r7
       addi r7, r7, 0x10
       mtspr IVOR10, r7
       addi r7, r7, 0x10
       mtspr IVOR11, r7
       addi r7, r7, 0x10
       mtspr IVOR12, r7
       addi r7, r7, 0x10
       mtspr IVOR13, r7
       addi r7, r7, 0x10
       mtspr IVOR14, r7
       addi r7, r7, 0x10
       mtspr IVOR15, r7
       addi r7, r7, 0x10
       mtspr IVOR32, r7
       addi r7, r7, 0x10
       mtspr IVOR33, r7
       addi r7, r7, 0x10
       mtspr IVOR34, r7
       isync

       /* check which core is excuting this code */
       mfspr r1, PIR
       cmpwi r1, 1
       beq .L_startCore1

       /* note: the following instructions must be executed only by core0.
                core0 is the master of the multicore system */

       /* configure the system clock */
       bl clock_init

       /* init the RAM ECC */
       bl initRamECC

       /* configure the wait state for FLASH and SRAM (MPC5643L defaults to one SRAM wait state) */
       /* flash_init() must be called from RAM in order to configure the FLASH */
       lis r7, flash_init@h
       ori r7, r7, flash_init@l
       lis r6, flash_init_end@h
       ori r6, r6, flash_init_end@l
       lis r8, __CORE0_STACK_BOTTOM@h
       ori r8, r8, __CORE0_STACK_BOTTOM@l
       mtctr r8
.L_continue_copy:
       lwz r0, 0(r7)
       stw r0, 0(r8)
       addi r7, r7, 4
       addi r8, r8, 4
       cmpw r6, r7
       bne .L_continue_copy
       /* update LR before jump to RAM */
       lis r0, setup_the_core0_stack@h
       ori r0, r0, setup_the_core0_stack@l
       mtlr r0
       /* jump to RAM code */
       bctr

       /* init the stack pointer for core0 */
setup_the_core0_stack:
       lis sp, __CORE0_STACK_TOP@h
       ori sp, sp, __CORE0_STACK_TOP@l

       /* call the C/C++ runtime initialization */
       b Startup_Init

.L_startCore1:
       /* init the stack pointer for core1 */
       lis sp, __CORE1_STACK_TOP@h
       ori sp, sp, __CORE1_STACK_TOP@l

       /* call the main function of core1 */
       b main1

.size _start, .-_start

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .boot,"ax"
.type disable_watchdog_timer_swt, @function
.align 2
.globl disable_watchdog_timer_swt

.set SWT_CR, 0xFFF38000
.set SWT_SR, 0xFFF38010

disable_watchdog_timer_swt:
             lis r7, SWT_SR@h
             ori r7, r7, SWT_SR@l
             lis  r6, 0
             ori r6, r6, 0xC520
             stw   r6, 0(r7)
             lis  r6, 0
             ori r6, r6, 0xD928
             stw   r6, 0(r7)
             lis r7, SWT_CR@h
             ori r7, r7, SWT_CR@l
             lwz     r6,0(r7)
             rlwinm  r6,r6,0,0,30
             stw     r6,0(r7)
             blr

  .size disable_watchdog_timer_swt, .-disable_watchdog_timer_swt

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .boot,"ax"
.type initRamECC, @function
.align 2
.globl initRamECC

initRamECC:
                   lis r5, __RAM_SIZE_IN_WORD@h
                   ori r5, r5, __RAM_SIZE_IN_WORD@l
                   lis r7, 0x4000
                   li  r6, 0
.L_initRamECC_loop:
                   stw   r6, 0(r7)
                   addi  r7, r7, 4
                   addi  r5, r5, -1
                   cmpwi r5, 0
                   bne   .L_initRamECC_loop
                   blr

  .size initRamECC, .-initRamECC

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.macro mmu_configure_tlb_entry  mas_0  mas_1  mas_2  mas_3

         .set MAS0  ,624
         .set MAS1  ,625
         .set MAS2  ,626
         .set MAS3  ,627
         .set MAS4  ,628
         .set MAS6  ,630

         lis r7, \mas_0@h
         ori r7, r7, \mas_0@l
         mtspr MAS0, r7
         isync
         lis r7, \mas_1@h
         ori r7, r7, \mas_1@l
         mtspr MAS1, r7
         isync
         lis r7, \mas_2@h
         ori r7, r7, \mas_2@l
         mtspr MAS2, r7
         isync
         lis r7, \mas_3@h
         ori r7, r7, \mas_3@l
         mtspr MAS3, r7
         isync
         tlbwe

.endm

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .boot,"ax"
.type mmu_init, @function
.align 2
.globl mmu_init

/*
  - The TLB is accessed indirectly through several MMU Assist (MAS) registers (MAS0 .. MAS6).

  - Software can write and read the MAS registers with mtspr(move to SPR) and mfspr (move from SPR) instructions.

  - A TLB write entry (tlbwe) instruction writes the MAS register values to a TLB entry..

  - The entry written is specified by the TLBSEL, and ESELCAM fields of the MAS0register
   - TLBSEL= ‘01’ for e200zX
   - ESELCAM= desired TLB entry (0..n)

 - At reset all but TLB entry 0 are invalidated
 -TLB entry 0 is loaded with the default values (4K page, Supervisor/User mode, Cache inhibited).
 -BAM code then initializes TLBs

 - MMU Assist Registers: MASx (x:0..6)
 - MMU Config Registers: MMUCFG, TLBCFG0, TLBCFG1

 -MAS0 bit fields: NVCAM[0:2]    : Software updates this field; it is copied to the ESELCAM field on a TLB Error
                   ESELCAM[16:18]: Entry select for TLBCAM
                   TLBSEL[28:29] : 01 --> TLBCAM

 -MAS1 bit fields: TSIZ[8:11] Supported page sizes are :

    0x000 : 1 Kbyte
    0x080 : 2 Kbytes
    0x100 : 4 Kbytes
    0x180 : 8 Kbytes
    0x200 : 16 Kbytes
    0x280 : 32 Kbytes
    0x300 : 64 Kbytes
    0x380 : 128 Kbytes
    0x400 : 256 Kbytes
    0x480 : 512 Kbytes
    0x500 : 1 Mbyte
    0x580 : 2 Mbytes
    0x600 : 4 Mbytes
    0x680 : 8 Mbytes
    0x700 : 16 Mbytes
    0x780 : 32 Mbytes
    0x800 : 64 Mbytes
    0x880 : 128 Mbytes
    0x900 : 256 Mbytes
    0x980 : 512 Mbytes
    0xA00 : 1 Gbyte
    0xA80 : 2 Gbytes
    0xB00 : 4 Gbytes

*/

mmu_init:

         .set  tlb_00 ,0x10000000
         .set  tlb_01 ,0x10010001
         .set  tlb_02 ,0x10020002
         .set  tlb_03 ,0x10030003
         .set  tlb_04 ,0x10040004
         .set  tlb_05 ,0x10050005
         .set  tlb_06 ,0x10060006
         .set  tlb_07 ,0x10070007
         .set  tlb_08 ,0x10080008
         .set  tlb_09 ,0x10090009
         .set  tlb_10 ,0x100A000A
         .set  tlb_11 ,0x100B000B
         .set  tlb_12 ,0x100C000C
         .set  tlb_13 ,0x100D000D
         .set  tlb_14 ,0x100E000E
         .set  tlb_15 ,0x100F000F

         mmu_configure_tlb_entry  tlb_00  0x80000500  0x00000000  0x0000003F  #0x0000_0000:1M   - Flash memory 
         mmu_configure_tlb_entry  tlb_01  0x80000200  0x000F0008  0x000F003F  #0x00F0_0000:16K  - Shadow block 
         mmu_configure_tlb_entry  tlb_02  0x80000380  0x40000008  0x4000003F  #0x4000_0000:128K - Static RAM 
         mmu_configure_tlb_entry  tlb_03  0x80000380  0x8FF0000A  0x8FF0003F  #0x8FF0_0000:128K - On-platform 1 peripherals
         mmu_configure_tlb_entry  tlb_04  0x80000480  0xC3F8000A  0xC3F8003F  #0xC3F8_0000:512k - Off-platform peripherals 
         mmu_configure_tlb_entry  tlb_05  0x80000480  0xFFE0000A  0xFFE0003F  #0xFFE0_0000:512K - Off-platform peripherals 
         mmu_configure_tlb_entry  tlb_06  0x80000480  0xFFF0000A  0xFFF0003F  #0xFFF0_0000:512K - On Platform 0 Peripherals 
         mmu_configure_tlb_entry  tlb_07  0x80000480  0xFFF8000A  0xFFF8003F  #0xFFF8_0000:512K - Off Platform Peripherals 

         blr

.size mmu_init, .-mmu_init

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .text,"ax"
.type __eabi, @function
.align 2
.globl __eabi

__eabi:
         blr

.size __eabi, .-__eabi

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .text,"ax"
.type get_core_id, @function
.align 2
.globl get_core_id

get_core_id:
         mfspr r3, PIR
         blr

.size get_core_id, .-get_core_id

/*******************************************************************************************
  \brief  void SysTick_Start(uint32_t timeout)
  
  \param  
  
  \return 
********************************************************************************************/
.section .text,"ax"
.type SysTick_Start, @function
.align 2
.globl SysTick_Start

SysTick_Start:
               mfspr r7, TCR
               lis r6, 0x440
               add r7, r7, r6
               mtspr TCR, r7
               lis r7,0x393
               ori r7, r7, 0x8700
               mtspr DEC, r3
               isync
               mtspr DECAR, r3
               wrteei 1
               isync
               blr

.size SysTick_Start, .-SysTick_Start

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.macro SaveCpuContext
  addi sp, sp, -8*35
  stw r0 , 0 *8(sp)
  stw r2 , 1 *8(sp)
  stw r3 , 2 *8(sp)
  stw r4 , 3 *8(sp)
  stw r5 , 4 *8(sp)
  stw r6 , 5 *8(sp)
  stw r7 , 6 *8(sp)
  stw r8 , 7 *8(sp)
  stw r9 , 8 *8(sp)
  stw r10, 9 *8(sp)
  stw r11, 10*8(sp)
  stw r12, 11*8(sp)
  stw r13, 12*8(sp)
  stw r14, 13*8(sp)
  stw r15, 14*8(sp)
  stw r16, 15*8(sp)
  stw r17, 16*8(sp)
  stw r18, 17*8(sp)
  stw r19, 18*8(sp)
  stw r20, 19*8(sp)
  stw r21, 20*8(sp)
  stw r22, 21*8(sp)
  stw r23, 22*8(sp)
  stw r24, 23*8(sp)
  stw r25, 24*8(sp)
  stw r26, 25*8(sp)
  stw r27, 26*8(sp)
  stw r28, 27*8(sp)
  stw r29, 28*8(sp)
  stw r30, 29*8(sp)
  stw r31, 30*8(sp)
  mflr r0
  stw r0 , 31*8(sp)
  mfcr r0
  stw r0 , 32*8(sp)
  mfctr r0
  stw r0 , 33*8(sp)
  mfxer r0
  stw r0 , 34*8(sp)
.endm

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.macro RestoreCpuContext
  lwz r0 , 31*8(sp)
  mtlr r0
  lwz r0 , 32*8(sp)
  mtcr r0
  lwz r0 , 33*8(sp)
  mtctr r0
  lwz r0 , 34*8(sp)
  mtxer r0
  lwz r0 , 0 *8(sp)
  lwz r2 , 1 *8(sp)
  lwz r3 , 2 *8(sp)
  lwz r4 , 3 *8(sp)
  lwz r5 , 4 *8(sp)
  lwz r6 , 5 *8(sp)
  lwz r7 , 6 *8(sp)
  lwz r8 , 7 *8(sp)
  lwz r9 , 8 *8(sp)
  lwz r10, 9 *8(sp)
  lwz r11, 10*8(sp)
  lwz r12, 11*8(sp)
  lwz r13, 12*8(sp)
  lwz r14, 13*8(sp)
  lwz r15, 14*8(sp)
  lwz r16, 15*8(sp)
  lwz r17, 16*8(sp)
  lwz r18, 17*8(sp)
  lwz r19, 18*8(sp)
  lwz r20, 19*8(sp)
  lwz r21, 20*8(sp)
  lwz r22, 21*8(sp)
  lwz r23, 22*8(sp)
  lwz r24, 23*8(sp)
  lwz r25, 24*8(sp)
  lwz r26, 25*8(sp)
  lwz r27, 26*8(sp)
  lwz r28, 27*8(sp)
  lwz r29, 28*8(sp)
  lwz r30, 29*8(sp)
  lwz r31, 30*8(sp)
  addi sp, sp, 8*35
.endm

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .text,"ax"
.type _SysTickWrapper, @function
.align 2
.globl _SysTickWrapper


_SysTickWrapper:
                 SaveCpuContext
                 lis r7, 0x0800
                 mtspr TSR, r7
                 bl SysTickIsr
                 RestoreCpuContext
                 rfi


.size _SysTickWrapper, .-_SysTickWrapper

/*******************************************************************************************
  \brief  
  
  \param  
  
  \return 
********************************************************************************************/
.section .text,"ax"
.type flash_init, @function
.align 2
.globl flash_init


flash_init:
            isync
            lis r3, 0x18C7
            ori r3, r3, 0xEDED
            lis r4, 0xC3F8
            ori r4, r4, 0x801C
            stw r3, 0(r4)
            isync
            blr

flash_init_end:

.size flash_init, .-flash_init

/************************************************************************************
  PowerPC EABI:

 ----------------------------------------------------------------------------------- 
| Register Type         | Register(s) | Saved by | Usage/Notes                      |
| --------------------- | ----------- | -------- | -------------------------------- |
| General Purpose (GPR) | r0          | Caller   | volatile, temporary              |
|                       | r1          | N/A      | stack pointer (8-byte alignment) |
|                       | r2          | N/A      | small data pointer/system use    |
|                       | r3–r4       | Caller   | function param/return value      |
|                       | r5–r10      | Caller   | function parameters              |
|                       | r11–r12     | Caller   | volatile, temporary              |
|                       | r13         | N/A      | small data pointer/system use    |
|                       | r14–r31     | Callee   | nonvolatile, must preserve       |
| --------------------- | ----------- | -------- | -------------------------------- |
| Floating Point (FPR)  | f0          | Caller   | volatile, temporary              |
|                       | f1          | Caller   | return value                     |
|                       | f2–f13      | Caller   | volatile, parameters             |
|                       | f14–f31     | Callee   | nonvolatile, must preserve       |
| --------------------- | ----------- | -------- | -------------------------------- |
| Special               | CR          | Caller   | volatile, condition register     |
|                       | LR          | Caller   | volatile, link register          |
|                       | CTR         | Caller   | volatile, count register         |
|                       | XER         | Caller   | volatile, exception register     |
 ----------------------------------------------------------------------------------- 
 
 *************************************************************************************/
