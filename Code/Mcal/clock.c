/******************************************************************************************
  Filename    : clock.c
  
  Core        : PowerPC e200z4
  
  MCU         : MPC5643L
    
  Author      : Chalandi Amine
 
  Owner       : Chalandi Amine
  
  Date        : 15.10.2025
  
  Description : Clock initialization for MPC5643L
  
******************************************************************************************/

//-----------------------------------------------------------------------------------------
// Includes
//-----------------------------------------------------------------------------------------
#include <stdint.h> 

//-----------------------------------------------------------------------------------------
// Macros
//-----------------------------------------------------------------------------------------

//-----------------------------------------------------------------------------------------
// Function Prototypes
//-----------------------------------------------------------------------------------------
void clock_init(void);

//-----------------------------------------------------------------------------------------
/// \brief  
///
/// \param  
///
/// \return 
//-----------------------------------------------------------------------------------------
void clock_init(void)
{
 /* This function is called before RAM and stack initialization, 
   so it must not use either the stack or the RAM. only register access */

  #define CGM_OC_EN   0xC3FE0370UL
  #define CGM_OCDS_SC 0xC3FE0374UL
  #define CGM_SC_SS   0xC3FE0378UL
  #define CGM_SC_DC0  0xC3FE037CUL
  #define CGM_AC0_SC  0xC3FE0380UL
  #define CGM_AC0_DC0 0xC3FE0384UL
  #define CGM_AC0_DC1 0xC3FE0385UL
  #define CGM_AC1_SC  0xC3FE0388UL
  #define CGM_AC1_DC0 0xC3FE038CUL
  #define CGM_AC2_SC  0xC3FE0390UL
  #define CGM_AC2_DC0 0xC3FE0394UL
  #define CGM_AC3_SC  0xC3FE0398UL
  #define CGM_AC4_SC  0xC3FE03A0UL
  #define FMPLL_0_CR  0xC3FE00A0UL
  #define FMPLL_1_CR  0xC3FE00C0UL
  #define ME_MCTL     0xC3FDC004UL
  #define ME_IS       0xC3FDC00CUL
  #define ME_RUN0_MC  0xC3FDC030UL
  #define ME_RUN_PC0  0xC3FDC080UL
  #define OSC_CTL     0xC3FE0000UL
  #define RGM_FES     0xC3FE4000UL

  /* the MCU boots into SAFE mode we have to switch it to RUN in order to initialize the clock */

  /* clear all functional events */
  *(volatile uint16_t*)(RGM_FES) = (uint16_t)0xFFFF;

  /*clear ME_IS*/
  *(volatile uint32_t*)(ME_IS) = 0xFUL;

  /* switch on PLL0, PLL1 and XOSC */
  *(volatile uint32_t*)(ME_RUN0_MC) |= 0xE0;
  *(volatile uint32_t*)(ME_RUN_PC0) |= 0x10;

  if(((*(volatile uint32_t*)(ME_MCTL)) & 0xF0000000UL) != 0x30000000UL)
  {
    /* switch to DRUN mode first to configure the PLL then to RUN0 to apply changes */
    *(volatile uint32_t*)(ME_MCTL) = 0x30005AF0UL;
    *(volatile uint32_t*)(ME_MCTL) = 0x3000A50FUL;
    
    /* wait until the target mode is completely switched to DRUN mode*/
    while(((*(volatile uint32_t*)(ME_MCTL)) & 0xF0000000UL) != 0x30000000UL);
  }

  /* select 40 MHz crystal osc in Aux Clock 3 Select Control */
  *(volatile uint32_t*)(CGM_AC3_SC) = 0x01000000UL;

  /* select 40 MHz crystal osc in Aux Clock 4 Select Control */
  *(volatile uint32_t*)(CGM_AC4_SC) = 0x01000000UL;

  /* configure FMPLL0 and FMPLL1 to 120 MHz
    PHI  = 120 MHz
    VCO  = 480 MHz
    ODF  = 4  -->      01 << 24
    IDF  = 8  -->    0111 << 26
    NDIV = 96 --> 1100000 << 16
  */
  *(volatile uint32_t*)(FMPLL_0_CR) = 0x1D600101UL;
  *(volatile uint32_t*)(FMPLL_1_CR) = 0x1D600001UL;


  /* switch system clock to PLL (for RUN0 target mode) */
  *(volatile uint32_t*)(ME_RUN0_MC) |= 4UL;
  
  /* force all registers to be written before switch to RUN0 */
  __asm("msync");
  __asm("isync");

  /* enter the RUN0 state to apply changes */
  *(volatile uint32_t*)(ME_MCTL) = 0x40005AF0UL;
  *(volatile uint32_t*)(ME_MCTL) = 0x4000A50FUL;

  /* wait until the target mode is completely switched to RUN0 mode */
  while(((*(volatile uint32_t*)(ME_MCTL)) & 0xF0000000UL) != 0x40000000UL);
}
