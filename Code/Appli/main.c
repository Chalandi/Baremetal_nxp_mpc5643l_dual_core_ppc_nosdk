/******************************************************************************************
  Filename    : main.c
  
  Core        : PowerPC e200z4
  
  MCU         : MPC5643L
    
  Author      : Chalandi Amine
 
  Owner       : Chalandi Amine
  
  Date        : 15.10.2025
  
  Description : Application main function
  
******************************************************************************************/

/*
LEDs :
   G[2]/GPIO[98] : PWM_TG2 (GREEN LED)
   G[3]/GPIO[99] : PWM_TG3 (RED LED)
   
   G[10]/GPIO[106] : PWM_TG10 (GREEN LED)
   G[11]/GPIO[107] : PWM_TG11 (RED LED)
*/

//-----------------------------------------------------------------------------------------
// Includes
//-----------------------------------------------------------------------------------------
#include <stdint.h> 
#include "MPC5643L.h"

//-----------------------------------------------------------------------------------------
// Macros
//-----------------------------------------------------------------------------------------
#define CPU_FREQ        120000000ul
#define ONE_HZ_BLINK_COUNTER  (uint32_t)(1 + (CPU_FREQ/2))

//-----------------------------------------------------------------------------------------
// Globals
//-----------------------------------------------------------------------------------------

//-----------------------------------------------------------------------------------------
// Function Prototypes
//-----------------------------------------------------------------------------------------
uint32_t get_core_id(void);
void SysTick_Start(uint32_t timeout);
void SysTickIsr(void);
void main1(void);
void init_clock(void);

//-----------------------------------------------------------------------------------------
/// \brief  
///
/// \param  
///
/// \return 
//-----------------------------------------------------------------------------------------
void main(void)
{
   /* configure pad 98 as output */
   (&SIUL)->PCR98.R = 0x4205;

   /* start the sys tick timer on core0 */
   SysTick_Start(ONE_HZ_BLINK_COUNTER);

   /* endless loop */
   while(1);
}

//-----------------------------------------------------------------------------------------
/// \brief  
///
/// \param  
///
/// \return 
//-----------------------------------------------------------------------------------------
void main1(void)
{
   /* configure pad 107 as output */
   (&SIUL)->PCR107.R = 0x4205;

   /* start the sys tick timer on core1 */
   SysTick_Start(ONE_HZ_BLINK_COUNTER);

   /* endless loop */
   while(1);
}

//-----------------------------------------------------------------------------------------
/// \brief  
///
/// \param  
///
/// \return 
//-----------------------------------------------------------------------------------------
void SysTickIsr(void)
{
  uint32_t ActiveCore = get_core_id();

  if(0UL == ActiveCore)
  {
    /* toggle the pin 98 (Green LED) */
    (&SIUL)->GPDO98.B.PDO ^=1u;
  }
  else if(1UL == ActiveCore)
  {
    /* toggle the pin 107 (Red LED) */
    (&SIUL)->GPDO107.B.PDO ^=1u;
  }
  else
  {
     /* unknown core id */
  }
}
