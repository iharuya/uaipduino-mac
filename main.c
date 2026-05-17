#include "ch32fun.h"

#define LED_PIN PA1

/**
次リセットボタンを押したときに起動するStartModeを指定する
*/
void SystemReset_StartMode(uint32_t Mode)
{
    FLASH->KEYR = FLASH_KEY1;
    FLASH->KEYR = FLASH_KEY2;
    FLASH->BOOT_MODEKEYR = FLASH_KEY1;
    FLASH->BOOT_MODEKEYR = FLASH_KEY2;
    FLASH->STATR &= ~Start_Mode_BOOT;
    if(Mode == Start_Mode_BOOT){
        FLASH->STATR |= Start_Mode_BOOT;
    }
    FLASH->CTLR |= (1<<7);
}

int main() {
  SystemInit();
  funGpioInitAll();

  // --- シームレススイッチ ---
  if (FLASH->STATR & Start_Mode_BOOT) {
      // リセットボタンが押されて再起動してきたとき
      // ブートローダ（ソフトウェアリセット）に行く前に、PCにUSB切断を通知する
      funPinMode(PD4, GPIO_Speed_10MHz | GPIO_CNF_OUT_PP);
      funDigitalWrite(PD4, FUN_LOW);
      Delay_Ms(100);
      NVIC_SystemReset();
  }
  SystemReset_StartMode(Start_Mode_BOOT);
  // --------------------------------

  funPinMode(LED_PIN, GPIO_Speed_10MHz | GPIO_CNF_OUT_PP);

  while (1) {
    funDigitalWrite(LED_PIN, FUN_HIGH);
    Delay_Ms(1000);
    funDigitalWrite(LED_PIN, FUN_LOW);
    Delay_Ms(1000);
  }
}