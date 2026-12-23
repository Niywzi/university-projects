/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.c
  * @brief          : Q3 - Ultrasonic and IR sensor with LCD
  ******************************************************************************
  */
/* USER CODE END Header */

/* Includes ------------------------------------------------------------------*/
#include "main.h"

/* Private includes ----------------------------------------------------------*/
/* USER CODE BEGIN Includes */
#include <stdio.h>
#include <stdint.h>
/* USER CODE END Includes */

/* Private typedef -----------------------------------------------------------*/
/* USER CODE BEGIN PTD */

/* USER CODE END PTD */

/* Private define ------------------------------------------------------------*/
/* USER CODE BEGIN PD */

// Ultrasonic sensor pins
#define TRIG_PORT GPIOA
#define TRIG_PIN  GPIO_PIN_5

#define ECHO_PORT GPIOA
#define ECHO_PIN  GPIO_PIN_6

// IR sensor output pin
#define IR_PORT GPIOA
#define IR_PIN  GPIO_PIN_7

// LCD pins definition
#define LCD_D4_PORT GPIOB
#define LCD_D4_PIN  GPIO_PIN_0

#define LCD_D5_PORT GPIOB
#define LCD_D5_PIN  GPIO_PIN_1

#define LCD_D6_PORT GPIOB
#define LCD_D6_PIN  GPIO_PIN_2

#define LCD_D7_PORT GPIOB
#define LCD_D7_PIN  GPIO_PIN_10

#define LCD_RS_PORT GPIOB
#define LCD_RS_PIN  GPIO_PIN_11

#define LCD_E_PORT  GPIOB
#define LCD_E_PIN   GPIO_PIN_12

// Timeout value for large simulated distances(should be smaller than 65535)
#define ULTRASONIC_TIMEOUT_US 65000UL

/* USER CODE END PD */

/* Private macro -------------------------------------------------------------*/
/* USER CODE BEGIN PM */

/* USER CODE END PM */

/* Private variables ---------------------------------------------------------*/
TIM_HandleTypeDef htim2;

/* USER CODE BEGIN PV */

// This variable stores the echo pulse time in microseconds
uint32_t echo_time_us = 0;

// This variable stores distance multiplied by 10
uint32_t distance_x10 = 0;

// This buffer is used for printing text on LCD
char lcd_buffer[17];

/* USER CODE END PV */

/* Private function prototypes -----------------------------------------------*/
void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void MX_TIM2_Init(void);

/* USER CODE BEGIN PFP */

void delay_us(uint16_t us);

void LCD_Enable_Pulse(void);
void LCD_Send_Nibble(uint8_t nibble);
void LCD_Send_Command(uint8_t cmd);
void LCD_Send_Data(uint8_t data);
void LCD_Init(void);
void LCD_Set_Cursor(uint8_t row, uint8_t col);
void LCD_Print(char *str);
void LCD_Print_Line(uint8_t row, char *str);

uint32_t Ultrasonic_Read_Time(void);

/* USER CODE END PFP */

/* Private user code ---------------------------------------------------------*/
/* USER CODE BEGIN 0 */

/*
  This function creates a delay in microseconds.
  TIM2 is configured so that each timer count is equal to 1 microsecond.
*/
void delay_us(uint16_t us)
{
  __HAL_TIM_SET_COUNTER(&htim2, 0);

  while (__HAL_TIM_GET_COUNTER(&htim2) < us)
  {
    // wait until timer reaches desired microseconds
  }
}

/*
  This function gives a short pulse to the LCD.
  LCD reads data when E pin receives this pulse.
*/
void LCD_Enable_Pulse(void)
{
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_SET);
  delay_us(2);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);
  delay_us(50);
}

/*
  This function sends 4 bits to LCD data pins D4 to D7.
*/
void LCD_Send_Nibble(uint8_t nibble)
{
  HAL_GPIO_WritePin(LCD_D4_PORT, LCD_D4_PIN, (nibble & 0x01) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D5_PORT, LCD_D5_PIN, (nibble & 0x02) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D6_PORT, LCD_D6_PIN, (nibble & 0x04) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D7_PORT, LCD_D7_PIN, (nibble & 0x08) ? GPIO_PIN_SET : GPIO_PIN_RESET);

  LCD_Enable_Pulse();
}

/*
  This function sends command to LCD.
  RS = 0 means the data is command.
*/
void LCD_Send_Command(uint8_t cmd)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send_Nibble(cmd >> 4);
  LCD_Send_Nibble(cmd & 0x0F);

  HAL_Delay(2);
}

/*
  This function sends one character to LCD.
  RS = 1 means the data is character.
*/
void LCD_Send_Data(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_SET);

  LCD_Send_Nibble(data >> 4);
  LCD_Send_Nibble(data & 0x0F);

  delay_us(50);
}

/*
  This function initializes the LCD in 4-bit mode.
*/
void LCD_Init(void)
{
  HAL_Delay(50);

  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);

  LCD_Send_Nibble(0x03);
  HAL_Delay(5);

  LCD_Send_Nibble(0x03);
  delay_us(150);

  LCD_Send_Nibble(0x03);
  delay_us(150);

  LCD_Send_Nibble(0x02);       // 4-bit mode

  LCD_Send_Command(0x28);      // 2 lines, 5x8 font
  LCD_Send_Command(0x0C);      // display ON, cursor OFF
  LCD_Send_Command(0x06);      // cursor moves right
  LCD_Send_Command(0x01);      // clear display

  HAL_Delay(2);
}

/*
  This function sets LCD cursor position.
  row = 0 means first line
  row = 1 means second line
*/
void LCD_Set_Cursor(uint8_t row, uint8_t col)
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

  LCD_Send_Command(address);
}

/*
  This function prints a string on LCD.
*/
void LCD_Print(char *str)
{
  while (*str)
  {
    LCD_Send_Data((uint8_t)(*str));
    str++;
  }
}

/*
  This function prints one full LCD line.
  It also adds spaces at the end so old characters disappear.
*/
void LCD_Print_Line(uint8_t row, char *str)
{
  uint8_t i = 0;

  LCD_Set_Cursor(row, 0);

  while (str[i] != '\0' && i < 16)
  {
    LCD_Send_Data((uint8_t)str[i]);
    i++;
  }

  while (i < 16)
  {
    LCD_Send_Data(' ');
    i++;
  }
}

/*
  This function sends trigger pulse and measures echo pulse width.

  First STM32 sends a 10 microsecond pulse to Trigger.
  Then it waits for Echo to become HIGH.
  The time that Echo remains HIGH is measured by TIM2.
*/
uint32_t Ultrasonic_Read_Time(void)
{
  uint32_t timeout = 0;
  uint32_t time = 0;

  // Make sure trigger is LOW before starting measurement
  HAL_GPIO_WritePin(TRIG_PORT, TRIG_PIN, GPIO_PIN_RESET);
  delay_us(2);

  // Send 10 us trigger pulse to ultrasonic sensor
  HAL_GPIO_WritePin(TRIG_PORT, TRIG_PIN, GPIO_PIN_SET);
  delay_us(10);
  HAL_GPIO_WritePin(TRIG_PORT, TRIG_PIN, GPIO_PIN_RESET);

  /*
    Wait until Echo becomes HIGH.
    If Echo never becomes HIGH, the function returns 0.
  */
  __HAL_TIM_SET_COUNTER(&htim2, 0);
  while (HAL_GPIO_ReadPin(ECHO_PORT, ECHO_PIN) == GPIO_PIN_RESET)
  {
    timeout = __HAL_TIM_GET_COUNTER(&htim2);

    // Larger timeout for large simulated distances
    if (timeout > ULTRASONIC_TIMEOUT_US)
    {
      return 0;
    }
  }

  /*
    Echo is HIGH now.
    The time of this HIGH pulse shows the time of ultrasonic wave hitting object and coming back
  */
  __HAL_TIM_SET_COUNTER(&htim2, 0);
  while (HAL_GPIO_ReadPin(ECHO_PORT, ECHO_PIN) == GPIO_PIN_SET)
  {
    time = __HAL_TIM_GET_COUNTER(&htim2);

    // Larger timeout for large simulated distances
    if (time > ULTRASONIC_TIMEOUT_US)
    {
      return 0;
    }
  }

  return time;
}

/* USER CODE END 0 */

/**
  * @brief  The application entry point.
  * @retval int
  */
int main(void)
{
  /* USER CODE BEGIN 1 */

  /* USER CODE END 1 */

  /* MCU Configuration--------------------------------------------------------*/

  HAL_Init();

  /* USER CODE BEGIN Init */

  /* USER CODE END Init */

  SystemClock_Config();

  /* USER CODE BEGIN SysInit */

  /* USER CODE END SysInit */

  MX_GPIO_Init();
  MX_TIM2_Init();

  /* USER CODE BEGIN 2 */

  // Start TIM2 because we need it for microsecond timing
  HAL_TIM_Base_Start(&htim2);

  // Initialize LCD
  LCD_Init();

  // Initial LCD message
  LCD_Print_Line(0, "Q3");
  LCD_Print_Line(1, "Sensors Ready");
  HAL_Delay(1000);

  /* USER CODE END 2 */

  /* Infinite loop */
  /* USER CODE BEGIN WHILE */
  while (1)
  {
    /* USER CODE END WHILE */

    /* USER CODE BEGIN 3 */

    // Read echo pulse time from ultrasonic sensor
    echo_time_us = Ultrasonic_Read_Time();

    if (echo_time_us == 0)
    {
      LCD_Print_Line(0, "Dist: OutRange");
    }
    else
    {
      /*
        Distance formula:
        distance_cm = echo_time_us / 58

        To avoid using float numbers we calculate distance * 10:
        distance_x10 = echo_time_us * 10 / 58
      */
      distance_x10 = (echo_time_us * 10UL) / 58UL;

      snprintf(lcd_buffer, sizeof(lcd_buffer), "Dist:%lu.%lu cm",
               (unsigned long)(distance_x10 / 10),
               (unsigned long)(distance_x10 % 10));

      LCD_Print_Line(0, lcd_buffer);
    }

    // Read IR sensor output and print message on LCD
    if (HAL_GPIO_ReadPin(IR_PORT, IR_PIN) == GPIO_PIN_SET)
    {
      LCD_Print_Line(1, "Object Detected");
    }
    else
    {
      LCD_Print_Line(1, "No Object");
    }

    HAL_Delay(30);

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
}

/**
  * @brief TIM2 Initialization Function
  * @param None
  * @retval None
  */
static void MX_TIM2_Init(void)
{
  TIM_ClockConfigTypeDef sClockSourceConfig = {0};
  TIM_MasterConfigTypeDef sMasterConfig = {0};

  htim2.Instance = TIM2;
  htim2.Init.Prescaler = 7;
  htim2.Init.CounterMode = TIM_COUNTERMODE_UP;
  htim2.Init.Period = 65535;
  htim2.Init.ClockDivision = TIM_CLOCKDIVISION_DIV1;
  htim2.Init.AutoReloadPreload = TIM_AUTORELOAD_PRELOAD_DISABLE;

  if (HAL_TIM_Base_Init(&htim2) != HAL_OK)
  {
    Error_Handler();
  }

  sClockSourceConfig.ClockSource = TIM_CLOCKSOURCE_INTERNAL;

  if (HAL_TIM_ConfigClockSource(&htim2, &sClockSourceConfig) != HAL_OK)
  {
    Error_Handler();
  }

  sMasterConfig.MasterOutputTrigger = TIM_TRGO_RESET;
  sMasterConfig.MasterSlaveMode = TIM_MASTERSLAVEMODE_DISABLE;

  if (HAL_TIMEx_MasterConfigSynchronization(&htim2, &sMasterConfig) != HAL_OK)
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

  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_5, GPIO_PIN_RESET);

  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 | GPIO_PIN_10
                          | GPIO_PIN_11 | GPIO_PIN_12, GPIO_PIN_RESET);

  GPIO_InitStruct.Pin = GPIO_PIN_5;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  GPIO_InitStruct.Pin = GPIO_PIN_6 | GPIO_PIN_7;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  GPIO_InitStruct.Pin = GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 | GPIO_PIN_10
                          | GPIO_PIN_11 | GPIO_PIN_12;

  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOB, &GPIO_InitStruct);
}

/* USER CODE BEGIN 4 */

/* USER CODE END 4 */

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
#endif /* USE_FULL_ASSERT */
