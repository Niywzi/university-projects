/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.c
  * @brief          : Q3 - LDR Sensor Module Simulation with STM32
  ******************************************************************************
  * In this project:
  * A0 of LDR circuit is connected to PA0 and read by ADC.
  * D0 of LDR circuit, after comparator and buffer, is connected to PA1.
  * LED is connected to PA2.
  * LCD is connected in 4-bit mode.
  ******************************************************************************
  */
/* USER CODE END Header */

/* Includes ------------------------------------------------------------------*/
#include "main.h"

/* USER CODE BEGIN Includes */
#include <stdio.h>
#include <string.h>
/* USER CODE END Includes */

/* Private variables ---------------------------------------------------------*/
ADC_HandleTypeDef hadc1;

/* USER CODE BEGIN PV */

/* LCD connections */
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

/* LDR digital output after LM393 and buffer */
#define LDR_D0_PORT GPIOA
#define LDR_D0_PIN  GPIO_PIN_1

/* LED connection */
#define LED_PORT GPIOA
#define LED_PIN  GPIO_PIN_2

/*
  ADC threshold for light detection.
  If ADC value is greater than this value, light condition is considered HIGH.
  You can change this value based on your simulation result.
*/
#define ADC_LIGHT_THRESHOLD 2000

/* USER CODE END PV */

/* Private function prototypes -----------------------------------------------*/
void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void MX_ADC1_Init(void);

/* USER CODE BEGIN PFP */
static void LCD_Enable(void);
static void LCD_Send4Bits(uint8_t data);
static void LCD_SendCmd(uint8_t cmd);
static void LCD_SendData(uint8_t data);
static void LCD_Init(void);
static void LCD_Clear(void);
static void LCD_SetCursor(uint8_t row, uint8_t col);
static void LCD_Print(char *str);

static uint32_t ADC_Read(void);
static uint32_t ADC_Read_Average(uint8_t samples);
/* USER CODE END PFP */

/* USER CODE BEGIN 0 */

/* This function creates the enable pulse for LCD */
static void LCD_Enable(void)
{
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_SET);
  HAL_Delay(1);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);
  HAL_Delay(1);
}

/* This function sends 4 bits to LCD */
static void LCD_Send4Bits(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_D4_PORT, LCD_D4_PIN, (data & 0x01) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D5_PORT, LCD_D5_PIN, (data & 0x02) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D6_PORT, LCD_D6_PIN, (data & 0x04) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D7_PORT, LCD_D7_PIN, (data & 0x08) ? GPIO_PIN_SET : GPIO_PIN_RESET);

  LCD_Enable();
}

/* This function sends command to LCD */
static void LCD_SendCmd(uint8_t cmd)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(cmd >> 4);
  LCD_Send4Bits(cmd & 0x0F);

  HAL_Delay(2);
}

/* This function sends one character to LCD */
static void LCD_SendData(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_SET);

  LCD_Send4Bits(data >> 4);
  LCD_Send4Bits(data & 0x0F);

  HAL_Delay(1);
}

/* This function initializes LCD in 4-bit mode */
static void LCD_Init(void)
{
  HAL_Delay(50);

  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(0x03);
  HAL_Delay(5);

  LCD_Send4Bits(0x03);
  HAL_Delay(1);

  LCD_Send4Bits(0x03);
  HAL_Delay(1);

  LCD_Send4Bits(0x02);

  LCD_SendCmd(0x28);   // 4-bit mode, 2-line LCD
  LCD_SendCmd(0x0C);   // display on, cursor off
  LCD_SendCmd(0x06);   // cursor moves right
  LCD_SendCmd(0x01);   // clear display

  HAL_Delay(2);
}

/* This function clears LCD */
static void LCD_Clear(void)
{
  LCD_SendCmd(0x01);
  HAL_Delay(2);
}

/* This function sets cursor position */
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

/* This function prints string on LCD */
static void LCD_Print(char *str)
{
  while (*str)
  {
    LCD_SendData((uint8_t)(*str));
    str++;
  }
}

/* This function reads ADC value from PA0 */
static uint32_t ADC_Read(void)
{
  uint32_t value = 0;

  HAL_ADC_Start(&hadc1);

  if (HAL_ADC_PollForConversion(&hadc1, 100) == HAL_OK)
  {
    value = HAL_ADC_GetValue(&hadc1);
  }

  HAL_ADC_Stop(&hadc1);

  return value;
}

/* This function reads ADC several times and returns average value */
static uint32_t ADC_Read_Average(uint8_t samples)
{
  uint32_t sum = 0;

  for (uint8_t i = 0; i < samples; i++)
  {
    sum += ADC_Read();
    HAL_Delay(2);
  }

  return sum / samples;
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
  MX_ADC1_Init();

  /* USER CODE BEGIN 2 */

  /*
    Calibration is used for better ADC result.
    If your CubeIDE gives error on this line, comment only this line.
  */
  HAL_ADCEx_Calibration_Start(&hadc1);

  LCD_Init();
  LCD_Clear();

  char line1[17];
  char line2[17];

  uint32_t adc_value = 0;
  uint32_t voltage_mv = 0;

  GPIO_PinState d0_state;
  uint8_t d0_value = 0;

  LCD_SetCursor(0, 0);
  LCD_Print("Q3 LDR Sensor");
  LCD_SetCursor(1, 0);
  LCD_Print("Starting...");
  HAL_Delay(1000);
  LCD_Clear();

  /* USER CODE END 2 */

  /* Infinite loop */
  while (1)
  {
    /* USER CODE BEGIN WHILE */

    /*
      Read analog output A0.
      A0 is connected to PA0, so ADC value changes with light intensity.
    */
    adc_value = ADC_Read_Average(10);

    /*
      Convert ADC value to voltage.
      ADC is 12-bit, so maximum value is 4095.
      Vref is 3.3V, so voltage is calculated in millivolts.
    */
    voltage_mv = (adc_value * 3300UL) / 4095UL;

    /*
      Read digital output D0.
      D0 comes from LM393 comparator and then passes through 74HC125 buffer.
      In this code D0 is only displayed on LCD.
    */
    d0_state = HAL_GPIO_ReadPin(LDR_D0_PORT, LDR_D0_PIN);

    if (d0_state == GPIO_PIN_SET)
    {
      d0_value = 1;
    }
    else
    {
      d0_value = 0;
    }

    /*
      LED control is based on ADC value, not D0.
      This makes the simulation stable even if comparator or buffer wiring has problem.
    */
    if (adc_value > ADC_LIGHT_THRESHOLD)
    {
      HAL_GPIO_WritePin(LED_PORT, LED_PIN, GPIO_PIN_SET);
      sprintf(line2, "V:%lu.%03lu HIGH", (unsigned long)(voltage_mv / 1000),
                                      (unsigned long)(voltage_mv % 1000));
    }
    else
    {
      HAL_GPIO_WritePin(LED_PORT, LED_PIN, GPIO_PIN_RESET);
      sprintf(line2, "V:%lu.%03lu LOW ", (unsigned long)(voltage_mv / 1000),
                                      (unsigned long)(voltage_mv % 1000));
    }

    /*
      First line shows ADC value and D0 state.
      Second line shows voltage and light condition.
    */
    sprintf(line1, "ADC:%4lu D0:%d", (unsigned long)adc_value, d0_value);

    LCD_Clear();

    LCD_SetCursor(0, 0);
    LCD_Print(line1);

    LCD_SetCursor(1, 0);
    LCD_Print(line2);

    HAL_Delay(300);

    /* USER CODE END WHILE */
  }
}

/**
  * @brief System Clock Configuration
  * @retval None
  */
void SystemClock_Config(void)
{
  RCC_OscInitTypeDef RCC_OscInitStruct = {0};
  RCC_ClkInitTypeDef RCC_ClkInitStruct = {0};
  RCC_PeriphCLKInitTypeDef PeriphClkInit = {0};

  RCC_OscInitStruct.OscillatorType = RCC_OSCILLATORTYPE_HSI;
  RCC_OscInitStruct.HSIState = RCC_HSI_ON;
  RCC_OscInitStruct.HSICalibrationValue = RCC_HSICALIBRATION_DEFAULT;
  RCC_OscInitStruct.PLL.PLLState = RCC_PLL_NONE;

  if (HAL_RCC_OscConfig(&RCC_OscInitStruct) != HAL_OK)
  {
    Error_Handler();
  }

  RCC_ClkInitStruct.ClockType = RCC_CLOCKTYPE_HCLK | RCC_CLOCKTYPE_SYSCLK |
                                RCC_CLOCKTYPE_PCLK1 | RCC_CLOCKTYPE_PCLK2;

  RCC_ClkInitStruct.SYSCLKSource = RCC_SYSCLKSOURCE_HSI;
  RCC_ClkInitStruct.AHBCLKDivider = RCC_SYSCLK_DIV1;
  RCC_ClkInitStruct.APB1CLKDivider = RCC_HCLK_DIV1;
  RCC_ClkInitStruct.APB2CLKDivider = RCC_HCLK_DIV1;

  if (HAL_RCC_ClockConfig(&RCC_ClkInitStruct, FLASH_LATENCY_0) != HAL_OK)
  {
    Error_Handler();
  }

  PeriphClkInit.PeriphClockSelection = RCC_PERIPHCLK_ADC;
  PeriphClkInit.AdcClockSelection = RCC_ADCPCLK2_DIV2;

  if (HAL_RCCEx_PeriphCLKConfig(&PeriphClkInit) != HAL_OK)
  {
    Error_Handler();
  }
}

/**
  * @brief ADC1 Initialization Function
  * @param None
  * @retval None
  */
static void MX_ADC1_Init(void)
{
  ADC_ChannelConfTypeDef sConfig = {0};

  /*
    ADC1 is used for reading A0 of LDR circuit.
    PA0 is ADC_CHANNEL_0.
  */
  hadc1.Instance = ADC1;
  hadc1.Init.ScanConvMode = ADC_SCAN_DISABLE;
  hadc1.Init.ContinuousConvMode = DISABLE;
  hadc1.Init.DiscontinuousConvMode = DISABLE;
  hadc1.Init.ExternalTrigConv = ADC_SOFTWARE_START;
  hadc1.Init.DataAlign = ADC_DATAALIGN_RIGHT;
  hadc1.Init.NbrOfConversion = 1;

  if (HAL_ADC_Init(&hadc1) != HAL_OK)
  {
    Error_Handler();
  }

  sConfig.Channel = ADC_CHANNEL_0;
  sConfig.Rank = ADC_REGULAR_RANK_1;

  /*
    Sampling time is set to a larger value to make sensor reading more stable.
  */
  sConfig.SamplingTime = ADC_SAMPLETIME_71CYCLES_5;

  if (HAL_ADC_ConfigChannel(&hadc1, &sConfig) != HAL_OK)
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

  /* Initial output states */
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_2, GPIO_PIN_RESET);

  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 |
                           GPIO_PIN_10 | GPIO_PIN_11 | GPIO_PIN_12,
                           GPIO_PIN_RESET);

  /*
    PA0 is analog input.
    A0 point of LDR circuit is connected to this pin.
  */
  GPIO_InitStruct.Pin = GPIO_PIN_0;
  GPIO_InitStruct.Mode = GPIO_MODE_ANALOG;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /*
    PA1 is digital input.
    D0 after comparator and buffer is connected to this pin.
  */
  GPIO_InitStruct.Pin = GPIO_PIN_1;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /*
    PA2 is digital output for LED.
  */
  GPIO_InitStruct.Pin = GPIO_PIN_2;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /*
    LCD pins are digital outputs.
    LCD is used in 4-bit mode.
    PB0  -> D4
    PB1  -> D5
    PB2  -> D6
    PB10 -> D7
    PB11 -> RS
    PB12 -> E
  */
  GPIO_InitStruct.Pin = GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 |
                        GPIO_PIN_10 | GPIO_PIN_11 | GPIO_PIN_12;

  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;

  HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);
}

/**
  * @brief  This function is executed in case of error occurrence.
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
