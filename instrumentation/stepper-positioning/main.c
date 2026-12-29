/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.c
  * @brief          : Main program body
  ******************************************************************************
  * @attention
  *
  * Copyright (c) 2026 STMicroelectronics.
  * All rights reserved.
  *
  * This software is licensed under terms that can be found in the LICENSE file
  * in the root directory of this software component.
  * If no LICENSE file comes with this software, it is provided AS-IS.
  *
  ******************************************************************************
  */
/* USER CODE END Header */

/* Includes ------------------------------------------------------------------*/
#include "main.h"

/* Private includes ----------------------------------------------------------*/
/* USER CODE BEGIN Includes */
#include <stdio.h>
/* USER CODE END Includes */

/* Private typedef -----------------------------------------------------------*/
/* USER CODE BEGIN PTD */

/* USER CODE END PTD */

/* Private define ------------------------------------------------------------*/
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

#define MAX_STEP_COUNT 100
/* USER CODE END PD */

/* Private macro -------------------------------------------------------------*/
/* USER CODE BEGIN PM */

/* USER CODE END PM */

/* Private variables ---------------------------------------------------------*/
TIM_HandleTypeDef htim3;

/* USER CODE BEGIN PV */
uint8_t step_index = 3;
uint8_t step_count = 0;
uint8_t reset_active = 0;

const uint8_t step_seq[4][4] =
{
  {1, 1, 0, 0},
  {0, 1, 1, 0},
  {0, 0, 1, 1},
  {1, 0, 0, 1}
};
/* USER CODE END PV */

/* Private function prototypes -----------------------------------------------*/
void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void MX_TIM3_Init(void);

/* USER CODE BEGIN PFP */
static void LCD_Enable(void);
static void LCD_Send4Bits(uint8_t data);
static void LCD_SendCmd(uint8_t cmd);
static void LCD_SendData(uint8_t data);
static void LCD_Init(void);
static void LCD_SetCursor(uint8_t row, uint8_t col);
static void LCD_Print(char *str);
static void LCD_Clear(void);

static void Stepper_Write(uint8_t index);
static void Stepper_CW(void);
static void Stepper_CCW(void);
static void Display_Status(uint8_t auto_mode);
/* USER CODE END PFP */

/* Private user code ---------------------------------------------------------*/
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
  HAL_Delay(40);

  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x03);
  HAL_Delay(1);
  LCD_Send4Bits(0x03);
  HAL_Delay(1);
  LCD_Send4Bits(0x02);

  LCD_SendCmd(0x28);
  LCD_SendCmd(0x0C);
  LCD_SendCmd(0x06);
  LCD_SendCmd(0x01);
  HAL_Delay(2);
}

static void LCD_SetCursor(uint8_t row, uint8_t col)
{
  uint8_t address;

  if(row == 0)
    address = 0x80 + col;
  else
    address = 0xC0 + col;

  LCD_SendCmd(address);
}

static void LCD_Print(char *str)
{
  while(*str)
  {
    LCD_SendData((uint8_t)(*str));
    str++;
  }
}

static void LCD_Clear(void)
{
  LCD_SendCmd(0x01);
  HAL_Delay(2);
}

static void Stepper_Write(uint8_t index)
{
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_0, step_seq[index][0] ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_1, step_seq[index][1] ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_2, step_seq[index][2] ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_3, step_seq[index][3] ? GPIO_PIN_SET : GPIO_PIN_RESET);
}

static void Stepper_CW(void)
{
  if(step_count < MAX_STEP_COUNT)
  {
    step_index = (step_index + 3) % 4;
    Stepper_Write(step_index);
    step_count++;
  }
}

static void Stepper_CCW(void)
{
  if(step_count > 0)
  {
    step_index = (step_index + 1) % 4;
    Stepper_Write(step_index);
    step_count--;
  }
}

static void Display_Status(uint8_t auto_mode)
{
  char line1[17];
  char line2[17];

  uint16_t angle_x10 = step_count * 18;

  snprintf(line1, sizeof(line1), "Angle:%3d.%d deg", angle_x10 / 10, angle_x10 % 10);

  if(reset_active)
    snprintf(line2, sizeof(line2), "Mode: Reset    ");
  else if(auto_mode)
    snprintf(line2, sizeof(line2), "Mode: Auto     ");
  else
    snprintf(line2, sizeof(line2), "Mode: Manual   ");

  LCD_Clear();

  LCD_SetCursor(0, 0);
  LCD_Print(line1);

  LCD_SetCursor(1, 0);
  LCD_Print(line2);
}
/* USER CODE END 0 */

/**
  * @brief  The application entry point.
  * @retval int
  */
int main(void)
{
  /* USER CODE BEGIN 1 */
  uint8_t cw_now = 0;
  uint8_t ccw_now = 0;
  uint8_t reset_now = 0;
  uint8_t auto_now = 0;

  uint8_t cw_last = 0;
  uint8_t ccw_last = 0;
  uint8_t reset_last = 0;
  uint8_t auto_last = 0;
  /* USER CODE END 1 */

  HAL_Init();

  SystemClock_Config();

  MX_GPIO_Init();
  MX_TIM3_Init();

  /* USER CODE BEGIN 2 */
  LCD_Init();

  auto_now = (HAL_GPIO_ReadPin(GPIOA, GPIO_PIN_6) == GPIO_PIN_SET);
  auto_last = auto_now;

  /* initial stepper position */
  Stepper_Write(step_index);
  HAL_Delay(80);

  __HAL_TIM_SET_COUNTER(&htim3, 0);
  __HAL_TIM_CLEAR_FLAG(&htim3, TIM_FLAG_UPDATE);
  HAL_TIM_Base_Start(&htim3);

  Display_Status(auto_now);
  /* USER CODE END 2 */

  /* Infinite loop */
  /* USER CODE BEGIN WHILE */
  while (1)
  {
    /* USER CODE END WHILE */

    /* USER CODE BEGIN 3 */
    cw_now = (HAL_GPIO_ReadPin(GPIOA, GPIO_PIN_4) == GPIO_PIN_SET);
    ccw_now = (HAL_GPIO_ReadPin(GPIOA, GPIO_PIN_5) == GPIO_PIN_SET);
    auto_now = (HAL_GPIO_ReadPin(GPIOA, GPIO_PIN_6) == GPIO_PIN_SET);
    reset_now = (HAL_GPIO_ReadPin(GPIOA, GPIO_PIN_7) == GPIO_PIN_SET);

    if(auto_now != auto_last)
    {
      __HAL_TIM_SET_COUNTER(&htim3, 0);
      __HAL_TIM_CLEAR_FLAG(&htim3, TIM_FLAG_UPDATE);
      Display_Status(auto_now);
      auto_last = auto_now;
    }

    if(reset_now && !reset_last && step_count == MAX_STEP_COUNT)
    {
      reset_active = 1;
      Display_Status(auto_now);
    }

    if(reset_active)
    {
      while(step_count > 0)
      {
        Stepper_CCW();
        Display_Status(auto_now);
        HAL_Delay(70);
      }

      reset_active = 0;
      __HAL_TIM_SET_COUNTER(&htim3, 0);
      __HAL_TIM_CLEAR_FLAG(&htim3, TIM_FLAG_UPDATE);
      Display_Status(auto_now);
    }

    if(!auto_now && !reset_active)
    {
      if(cw_now && !cw_last)
      {
        Stepper_CW();
        Display_Status(auto_now);
      }

      if(ccw_now && !ccw_last)
      {
        Stepper_CCW();
        Display_Status(auto_now);
      }
    }

    if(__HAL_TIM_GET_FLAG(&htim3, TIM_FLAG_UPDATE) != RESET)
    {
      __HAL_TIM_CLEAR_FLAG(&htim3, TIM_FLAG_UPDATE);

      if(auto_now && !reset_active && step_count < MAX_STEP_COUNT)
      {
        Stepper_CW();
        Display_Status(auto_now);
      }
    }

    cw_last = cw_now;
    ccw_last = ccw_now;
    reset_last = reset_now;

    HAL_Delay(20);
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

  RCC_ClkInitStruct.ClockType = RCC_CLOCKTYPE_HCLK|RCC_CLOCKTYPE_SYSCLK
                              |RCC_CLOCKTYPE_PCLK1|RCC_CLOCKTYPE_PCLK2;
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
  * @brief TIM3 Initialization Function
  * @param None
  * @retval None
  */
static void MX_TIM3_Init(void)
{
  TIM_ClockConfigTypeDef sClockSourceConfig = {0};
  TIM_MasterConfigTypeDef sMasterConfig = {0};

  htim3.Instance = TIM3;
  htim3.Init.Prescaler = 7999;
  htim3.Init.CounterMode = TIM_COUNTERMODE_UP;
  htim3.Init.Period = 1999;
  htim3.Init.ClockDivision = TIM_CLOCKDIVISION_DIV1;
  htim3.Init.AutoReloadPreload = TIM_AUTORELOAD_PRELOAD_DISABLE;

  if (HAL_TIM_Base_Init(&htim3) != HAL_OK)
  {
    Error_Handler();
  }

  sClockSourceConfig.ClockSource = TIM_CLOCKSOURCE_INTERNAL;

  if (HAL_TIM_ConfigClockSource(&htim3, &sClockSourceConfig) != HAL_OK)
  {
    Error_Handler();
  }

  sMasterConfig.MasterOutputTrigger = TIM_TRGO_RESET;
  sMasterConfig.MasterSlaveMode = TIM_MASTERSLAVEMODE_DISABLE;

  if (HAL_TIMEx_MasterConfigSynchronization(&htim3, &sMasterConfig) != HAL_OK)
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

  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_0|GPIO_PIN_1|GPIO_PIN_2|GPIO_PIN_3, GPIO_PIN_RESET);

  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0|GPIO_PIN_1|GPIO_PIN_2|GPIO_PIN_10
                          |GPIO_PIN_11|GPIO_PIN_12, GPIO_PIN_RESET);

  GPIO_InitStruct.Pin = GPIO_PIN_0|GPIO_PIN_1|GPIO_PIN_2|GPIO_PIN_3;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  GPIO_InitStruct.Pin = GPIO_PIN_4|GPIO_PIN_5|GPIO_PIN_6|GPIO_PIN_7;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_PULLDOWN;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  GPIO_InitStruct.Pin = GPIO_PIN_0|GPIO_PIN_1|GPIO_PIN_2|GPIO_PIN_10
                          |GPIO_PIN_11|GPIO_PIN_12;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);
}

/* USER CODE BEGIN 4 */

/* USER CODE END 4 */

void Error_Handler(void)
{
  /* USER CODE BEGIN Error_Handler_Debug */
  __disable_irq();
  while (1)
  {
  }
  /* USER CODE END Error_Handler_Debug */
}

#ifdef USE_FULL_ASSERT
void assert_failed(uint8_t *file, uint32_t line)
{
  /* USER CODE BEGIN 6 */

  /* USER CODE END 6 */
}
#endif /* USE_FULL_ASSERT */
