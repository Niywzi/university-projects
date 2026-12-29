/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.c
  * @brief          : Flow sensor frequency measurement with STM32 and LCD
  ******************************************************************************
  */
/* USER CODE END Header */

/* Includes ------------------------------------------------------------------*/
#include "main.h"

/* USER CODE BEGIN Includes */
#include <stdio.h>
#include <string.h>
/* USER CODE END Includes */

/* Private typedef -----------------------------------------------------------*/
/* USER CODE BEGIN PTD */

/* USER CODE END PTD */

/* Private define ------------------------------------------------------------*/
/* USER CODE BEGIN PD */

/* LCD pin connections */
#define LCD_RS_PORT GPIOB
#define LCD_RS_PIN  GPIO_PIN_11

#define LCD_E_PORT  GPIOB
#define LCD_E_PIN   GPIO_PIN_12

#define LCD_D4_PORT GPIOB
#define LCD_D4_PIN  GPIO_PIN_0

#define LCD_D5_PORT GPIOB
#define LCD_D5_PIN  GPIO_PIN_1

#define LCD_D6_PORT GPIOB
#define LCD_D6_PIN  GPIO_PIN_2

#define LCD_D7_PORT GPIOB
#define LCD_D7_PIN  GPIO_PIN_10

/* USER CODE END PD */

/* Private macro -------------------------------------------------------------*/
/* USER CODE BEGIN PM */

/* USER CODE END PM */

/* Private variables ---------------------------------------------------------*/

/* USER CODE BEGIN PV */

/* This variable counts input pulses from the CLOCK signal */
volatile uint32_t pulse_count = 0;

/* USER CODE END PV */

/* Private function prototypes -----------------------------------------------*/
void SystemClock_Config(void);
static void MX_GPIO_Init(void);

/* USER CODE BEGIN PFP */

/* LCD functions */
static void LCD_Enable(void);
static void LCD_Send4Bits(uint8_t data);
static void LCD_SendCmd(uint8_t cmd);
static void LCD_SendData(uint8_t data);
static void LCD_Init(void);
static void LCD_Clear(void);
static void LCD_SetCursor(uint8_t row, uint8_t col);
static void LCD_Print(char *str);

/* USER CODE END PFP */

/* Private user code ---------------------------------------------------------*/
/* USER CODE BEGIN 0 */

/* This function creates one enable pulse for the LCD */
static void LCD_Enable(void)
{
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_SET);
  HAL_Delay(1);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);
  HAL_Delay(1);
}

/* This function sends 4 bits to the LCD data pins */
static void LCD_Send4Bits(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_D4_PORT, LCD_D4_PIN, (data & 0x01) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D5_PORT, LCD_D5_PIN, (data & 0x02) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D6_PORT, LCD_D6_PIN, (data & 0x04) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D7_PORT, LCD_D7_PIN, (data & 0x08) ? GPIO_PIN_SET : GPIO_PIN_RESET);

  LCD_Enable();
}

/* This function sends a command to the LCD */
static void LCD_SendCmd(uint8_t cmd)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(cmd >> 4);
  LCD_Send4Bits(cmd & 0x0F);

  HAL_Delay(2);
}

/* This function sends one character to the LCD */
static void LCD_SendData(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_SET);

  LCD_Send4Bits(data >> 4);
  LCD_Send4Bits(data & 0x0F);

  HAL_Delay(1);
}

/* This function starts the LCD in 4-bit mode */
static void LCD_Init(void)
{
  HAL_Delay(50);

  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x02);
  HAL_Delay(5);

  LCD_SendCmd(0x28);   /* 4-bit mode, 2 lines */
  LCD_SendCmd(0x0C);   /* Display ON, cursor OFF */
  LCD_SendCmd(0x06);   /* Move cursor to the right */
  LCD_Clear();
}

/* This function clears the LCD */
static void LCD_Clear(void)
{
  LCD_SendCmd(0x01);
  HAL_Delay(2);
}

/* This function sets the LCD cursor position */
static void LCD_SetCursor(uint8_t row, uint8_t col)
{
  uint8_t address;

  if (row == 0)
  {
    address = 0x80 + col;
  }
  else
  {
    address = 0xC0 + col;
  }

  LCD_SendCmd(address);
}

/* This function prints a string on the LCD */
static void LCD_Print(char *str)
{
  while (*str)
  {
    LCD_SendData((uint8_t)(*str));
    str++;
  }
}

/* This callback runs every time PA0 gets a rising edge */
void HAL_GPIO_EXTI_Callback(uint16_t GPIO_Pin)
{
  if (GPIO_Pin == GPIO_PIN_0)
  {
    pulse_count++;
  }
}

/* This is the interrupt function for PA0 */
/* Delete this function only if CubeIDE gives duplicate definition error */
void EXTI0_IRQHandler(void)
{
  HAL_GPIO_EXTI_IRQHandler(GPIO_PIN_0);
}

/* USER CODE END 0 */

/**
  * @brief  The application entry point.
  * @retval int
  */
int main(void)
{
  HAL_Init();

  SystemClock_Config();

  MX_GPIO_Init();

  /* USER CODE BEGIN 2 */

  LCD_Init();
  LCD_Clear();

  LCD_SetCursor(0, 0);
  LCD_Print("Flow Sensor");

  LCD_SetCursor(1, 0);
  LCD_Print("Starting...");
  HAL_Delay(1000);

  LCD_Clear();

  uint32_t last_time = HAL_GetTick();

  char line1[17];
  char line2[17];

  /* USER CODE END 2 */

  /* Infinite loop */
  /* USER CODE BEGIN WHILE */
  while (1)
  {
    uint32_t now = HAL_GetTick();

    /* Update the LCD once every 1 second */
    if ((now - last_time) >= 1000)
    {
      uint32_t elapsed = now - last_time;
      last_time = now;

      /* Read the pulse count safely */
      __disable_irq();
      uint32_t pulses = pulse_count;
      pulse_count = 0;
      __enable_irq();

      /*
        frequency_x10 means frequency multiplied by 10.
        Example: 15.0 Hz is stored as 150.
      */
      uint32_t frequency_x10 = (pulses * 10000UL) / elapsed;

      /*
        Sensor equation:
        f = 7.5 * Q

        So:
        Q = f / 7.5

        flow_x10 means flow multiplied by 10.
        This avoids using float numbers.
      */
      uint32_t flow_x10 = (frequency_x10 * 2UL) / 15UL;

      snprintf(line1, sizeof(line1), "Freq:%3lu.%luHz",
               frequency_x10 / 10,
               frequency_x10 % 10);

      snprintf(line2, sizeof(line2), "Flow:%3lu.%luL/m",
               flow_x10 / 10,
               flow_x10 % 10);

      LCD_Clear();

      LCD_SetCursor(0, 0);
      LCD_Print(line1);

      LCD_SetCursor(1, 0);
      LCD_Print(line2);
    }

    /* USER CODE END WHILE */

    /* USER CODE BEGIN 3 */
  }
  /* USER CODE END 3 */
}

/**
  * @brief System Clock Configuration
  * @retval None
  */
void SystemClock_Config(void)
{
  RCC_OscInitTypeDef RCC_OscInitStruct = {0};
  RCC_ClkInitTypeDef RCC_ClkInitStruct = {0};

  RCC_OscInitStruct.OscillatorType = RCC_OSCILLATORTYPE_HSI;
  RCC_OscInitStruct.HSIState = RCC_HSI_ON;
  RCC_OscInitStruct.HSICalibrationValue = RCC_HSICALIBRATION_DEFAULT;
  RCC_OscInitStruct.PLL.PLLState = RCC_PLL_NONE;

  if (HAL_RCC_OscConfig(&RCC_OscInitStruct) != HAL_OK)
  {
    Error_Handler();
  }

  RCC_ClkInitStruct.ClockType = RCC_CLOCKTYPE_HCLK |
                                RCC_CLOCKTYPE_SYSCLK |
                                RCC_CLOCKTYPE_PCLK1 |
                                RCC_CLOCKTYPE_PCLK2;

  RCC_ClkInitStruct.SYSCLKSource = RCC_SYSCLKSOURCE_HSI;
  RCC_ClkInitStruct.AHBCLKDivider = RCC_SYSCLK_DIV1;
  RCC_ClkInitStruct.APB1CLKDivider = RCC_HCLK_DIV1;
  RCC_ClkInitStruct.APB2CLKDivider = RCC_HCLK_DIV1;

  if (HAL_RCC_ClockConfig(&RCC_ClkInitStruct, FLASH_LATENCY_0) != HAL_OK)
  {
    Error_Handler();
  }
}

/**
  * @brief GPIO Initialization Function
  * @param None
  * @retval None
  */
static void MX_GPIO_Init(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  /* Enable GPIO clocks */
  __HAL_RCC_GPIOA_CLK_ENABLE();
  __HAL_RCC_GPIOB_CLK_ENABLE();
  __HAL_RCC_AFIO_CLK_ENABLE();

  /* Disable JTAG and keep SWD active */
  __HAL_AFIO_REMAP_SWJ_NOJTAG();

  /* Set LCD pins to low at the start */
  HAL_GPIO_WritePin(GPIOB,
                    GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 |
                    GPIO_PIN_10 | GPIO_PIN_11 | GPIO_PIN_12,
                    GPIO_PIN_RESET);

  /* PA0 is the pulse input from the CLOCK component */
  GPIO_InitStruct.Pin = GPIO_PIN_0;
  GPIO_InitStruct.Mode = GPIO_MODE_IT_RISING;
  GPIO_InitStruct.Pull = GPIO_PULLDOWN;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /* LCD pins are digital outputs */
  GPIO_InitStruct.Pin = GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 |
                        GPIO_PIN_10 | GPIO_PIN_11 | GPIO_PIN_12;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);

  /* Enable interrupt for PA0 */
  HAL_NVIC_SetPriority(EXTI0_IRQn, 0, 0);
  HAL_NVIC_EnableIRQ(EXTI0_IRQn);
}

/**
  * @brief  This function runs if an error happens
  * @retval None
  */
void Error_Handler(void)
{
  __disable_irq();

  while (1)
  {
  }
}

#ifdef USE_FULL_ASSERT
void assert_failed(uint8_t *file, uint32_t line)
{
}
#endif
