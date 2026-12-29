/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.c
  * @brief          : Main program body
  ******************************************************************************
  */
/* USER CODE END Header */

/* Includes ------------------------------------------------------------------*/
#include "main.h"

/* Private includes ----------------------------------------------------------*/
/* USER CODE BEGIN Includes */
#include <stdio.h>
/* USER CODE END Includes */

/* Private variables ---------------------------------------------------------*/
ADC_HandleTypeDef hadc1;

/* USER CODE BEGIN PD */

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

#define ADC_REF_VOLTAGE        5.0f
#define SENSOR_SUPPLY_VOLTAGE  5.0f

#define MPX_OFFSET             0.0815f
#define MPX_SENSITIVITY        0.009f

/* USER CODE END PD */

/* USER CODE BEGIN PV */

uint32_t adc_value = 0;
float v_sensor = 0.0f;
float pressure_kpa = 0.0f;

int32_t pressure_x100 = 0;
char lcd_buffer[17];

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

/* USER CODE END PFP */

/* USER CODE BEGIN 0 */

static void LCD_Enable(void)
{
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_SET);
  HAL_Delay(1);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);
  HAL_Delay(1);
}

static void LCD_Send4Bits(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_D4_PORT, LCD_D4_PIN, (data & 0x01) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D5_PORT, LCD_D5_PIN, (data & 0x02) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D6_PORT, LCD_D6_PIN, (data & 0x04) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D7_PORT, LCD_D7_PIN, (data & 0x08) ? GPIO_PIN_SET : GPIO_PIN_RESET);

  LCD_Enable();
}

static void LCD_SendCmd(uint8_t cmd)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(cmd >> 4);
  LCD_Send4Bits(cmd & 0x0F);

  HAL_Delay(2);
}

static void LCD_SendData(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_SET);

  LCD_Send4Bits(data >> 4);
  LCD_Send4Bits(data & 0x0F);

  HAL_Delay(1);
}

static void LCD_Init(void)
{
  HAL_Delay(50);

  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x02);
  HAL_Delay(5);

  LCD_SendCmd(0x28);   // LCD 4-bit, 2 lines
  LCD_SendCmd(0x0C);   // Display on
  LCD_SendCmd(0x06);   // Move cursor right
  LCD_SendCmd(0x01);   // Clear LCD
  HAL_Delay(5);
}

static void LCD_Clear(void)
{
  LCD_SendCmd(0x01);
  HAL_Delay(2);
}

static void LCD_SetCursor(uint8_t row, uint8_t col)
{
  if(row == 0)
  {
    LCD_SendCmd(0x80 + col);
  }
  else
  {
    LCD_SendCmd(0xC0 + col);
  }
}

static void LCD_Print(char *str)
{
  while(*str)
  {
    LCD_SendData((uint8_t)*str);
    str++;
  }
}

static uint32_t ADC_Read(void)
{
  uint32_t value = 0;

  HAL_ADC_Start(&hadc1);

  if(HAL_ADC_PollForConversion(&hadc1, 100) == HAL_OK)
  {
    value = HAL_ADC_GetValue(&hadc1);
  }

  HAL_ADC_Stop(&hadc1);

  return value;
}

/* USER CODE END 0 */

int main(void)
{
  HAL_Init();

  SystemClock_Config();

  MX_GPIO_Init();
  MX_ADC1_Init();

  /* USER CODE BEGIN 2 */

  HAL_ADCEx_Calibration_Start(&hadc1);

  LCD_Init();
  LCD_Clear();

  /* USER CODE END 2 */

  while (1)
  {
    /* USER CODE BEGIN 3 */

    adc_value = ADC_Read();

    // Convert ADC value to sensor voltage
    v_sensor = ((float)adc_value * ADC_REF_VOLTAGE) / 4095.0f;

    // Convert sensor voltage to pressure in kPa
    pressure_kpa = ((v_sensor / SENSOR_SUPPLY_VOLTAGE) + MPX_OFFSET) / MPX_SENSITIVITY;

    if(pressure_kpa < 0.0f)
    {
      pressure_kpa = 0.0f;
    }

    pressure_x100 = (int32_t)(pressure_kpa * 100.0f + 0.5f);

    LCD_Clear();

    LCD_SetCursor(0, 0);
    LCD_Print("Pressure:");

    LCD_SetCursor(1, 0);
    sprintf(lcd_buffer, "%ld.%02ld kPa",
            (long)(pressure_x100 / 100),
            (long)(pressure_x100 % 100));

    LCD_Print(lcd_buffer);

    HAL_Delay(1000);

    /* USER CODE END 3 */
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

  RCC_ClkInitStruct.ClockType = RCC_CLOCKTYPE_HCLK | RCC_CLOCKTYPE_SYSCLK
                              | RCC_CLOCKTYPE_PCLK1 | RCC_CLOCKTYPE_PCLK2;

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

  __HAL_RCC_GPIOA_CLK_ENABLE();
  __HAL_RCC_GPIOB_CLK_ENABLE();

  // PA0 is used for ADC input
  GPIO_InitStruct.Pin = GPIO_PIN_0;
  GPIO_InitStruct.Mode = GPIO_MODE_ANALOG;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 |
                           GPIO_PIN_10 | GPIO_PIN_11 | GPIO_PIN_12,
                           GPIO_PIN_RESET);

  // LCD pins
  GPIO_InitStruct.Pin = GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 |
                        GPIO_PIN_10 | GPIO_PIN_11 | GPIO_PIN_12;

  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;

  HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);
}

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
#endif /* USE_FULL_ASSERT */
