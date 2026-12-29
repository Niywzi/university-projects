/* USER CODE BEGIN Header */
/**
  ******************************************************************************
  * @file           : main.c
  * @brief          : Main program body
  ******************************************************************************
  */
/* USER CODE END Header */

#include "main.h"

/* USER CODE BEGIN Includes */
#include <stdio.h>
#include <string.h>
/* USER CODE END Includes */

/* Private variables ---------------------------------------------------------*/
TIM_HandleTypeDef htim2;
TIM_HandleTypeDef htim3;

/* USER CODE BEGIN PV */

/* LCD pins */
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

/* Buttons */
#define BTN_UP_PORT     GPIOA
#define BTN_UP_PIN      GPIO_PIN_0
#define BTN_DOWN_PORT   GPIOA
#define BTN_DOWN_PIN    GPIO_PIN_1
#define BTN_MENU_PORT   GPIOA
#define BTN_MENU_PIN    GPIO_PIN_4

/* DHT11 */
#define DHT_PORT GPIOA
#define DHT_PIN  GPIO_PIN_5

/* Outputs */
#define HEATER_PORT GPIOA
#define HEATER_PIN  GPIO_PIN_2

#define HUMID_PORT GPIOA
#define HUMID_PIN  GPIO_PIN_3

uint8_t temperature = 0;
uint8_t humidity = 0;

uint8_t temp_setpoint = 30;
uint8_t hum_setpoint = 50;

uint8_t mode = 0;      // 0: main page, 1: set temp, 2: set humidity
uint8_t fan_duty = 0;
uint8_t dht_ok = 0;

uint16_t dht_width[40];

/* USER CODE END PV */

void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void MX_TIM2_Init(void);
static void MX_TIM3_Init(void);

/* USER CODE BEGIN PFP */
void Delay_us(uint16_t us);

void LCD_Enable(void);
void LCD_Send4Bits(uint8_t data);
void LCD_SendCmd(uint8_t cmd);
void LCD_SendData(uint8_t data);
void LCD_Init(void);
void LCD_Clear(void);
void LCD_SetCursor(uint8_t row, uint8_t col);
void LCD_Print(char *str);
void LCD_PrintLine(uint8_t row, char *str);

void DHT_SetOutput(void);
void DHT_SetInput(void);
void DHT_Start(void);
uint8_t DHT_CheckResponse(void);
uint8_t DHT_TryDecode(uint8_t *temp, uint8_t *hum, uint16_t threshold, int8_t shift);
uint8_t DHT_ReadData(uint8_t *temp, uint8_t *hum);

void LCD_Update(void);
void Control_Update(void);
void Fan_SetDuty(uint8_t duty);
uint8_t Button_Pressed(GPIO_TypeDef *port, uint16_t pin, uint8_t *last_state);
/* USER CODE END PFP */

/* USER CODE BEGIN 0 */

void Delay_us(uint16_t us)
{
  __HAL_TIM_SET_COUNTER(&htim2, 0);
  while (__HAL_TIM_GET_COUNTER(&htim2) < us);
}

/* LCD functions */

void LCD_Enable(void)
{
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_SET);
  Delay_us(2);
  HAL_GPIO_WritePin(LCD_E_PORT, LCD_E_PIN, GPIO_PIN_RESET);
  Delay_us(50);
}

void LCD_Send4Bits(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_D4_PORT, LCD_D4_PIN, (data & 0x01) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D5_PORT, LCD_D5_PIN, (data & 0x02) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D6_PORT, LCD_D6_PIN, (data & 0x04) ? GPIO_PIN_SET : GPIO_PIN_RESET);
  HAL_GPIO_WritePin(LCD_D7_PORT, LCD_D7_PIN, (data & 0x08) ? GPIO_PIN_SET : GPIO_PIN_RESET);

  LCD_Enable();
}

void LCD_SendCmd(uint8_t cmd)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(cmd >> 4);
  LCD_Send4Bits(cmd & 0x0F);

  if (cmd == 0x01 || cmd == 0x02)
    HAL_Delay(2);
}

void LCD_SendData(uint8_t data)
{
  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_SET);

  LCD_Send4Bits(data >> 4);
  LCD_Send4Bits(data & 0x0F);
}

void LCD_Init(void)
{
  HAL_Delay(40);

  HAL_GPIO_WritePin(LCD_RS_PORT, LCD_RS_PIN, GPIO_PIN_RESET);

  LCD_Send4Bits(0x03);
  HAL_Delay(5);
  LCD_Send4Bits(0x03);
  Delay_us(150);
  LCD_Send4Bits(0x03);
  LCD_Send4Bits(0x02);

  LCD_SendCmd(0x28);   // 4-bit mode, 2 lines
  LCD_SendCmd(0x0C);   // display on, cursor off
  LCD_SendCmd(0x06);   // cursor moves right
  LCD_Clear();
}

void LCD_Clear(void)
{
  LCD_SendCmd(0x01);
  HAL_Delay(2);
}

void LCD_SetCursor(uint8_t row, uint8_t col)
{
  if (row == 0)
    LCD_SendCmd(0x80 + col);
  else
    LCD_SendCmd(0xC0 + col);
}

void LCD_Print(char *str)
{
  while (*str)
  {
    LCD_SendData(*str);
    str++;
  }
}

void LCD_PrintLine(uint8_t row, char *str)
{
  char line[17];
  uint8_t i;

  for (i = 0; i < 16; i++)
    line[i] = ' ';

  line[16] = '\0';

  for (i = 0; i < 16 && str[i] != '\0'; i++)
    line[i] = str[i];

  LCD_SetCursor(row, 0);
  LCD_Print(line);
}

/* DHT11 functions */

void DHT_SetOutput(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  GPIO_InitStruct.Pin = DHT_PIN;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_OD;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;

  HAL_GPIO_Init(DHT_PORT, &GPIO_InitStruct);
}

void DHT_SetInput(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  GPIO_InitStruct.Pin = DHT_PIN;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_PULLUP;

  HAL_GPIO_Init(DHT_PORT, &GPIO_InitStruct);
}

void DHT_Start(void)
{
  DHT_SetOutput();

  // start signal for DHT11
  HAL_GPIO_WritePin(DHT_PORT, DHT_PIN, GPIO_PIN_RESET);
  HAL_Delay(20);

  HAL_GPIO_WritePin(DHT_PORT, DHT_PIN, GPIO_PIN_SET);
  Delay_us(40);

  DHT_SetInput();
}

uint8_t DHT_CheckResponse(void)
{
  uint16_t timeout = 0;

  // wait for DHT response low
  while (HAL_GPIO_ReadPin(DHT_PORT, DHT_PIN) == GPIO_PIN_SET)
  {
    Delay_us(1);
    timeout++;

    if (timeout > 2000)
      return 0;
  }

  // wait until low pulse ends
  timeout = 0;
  while (HAL_GPIO_ReadPin(DHT_PORT, DHT_PIN) == GPIO_PIN_RESET)
  {
    Delay_us(1);
    timeout++;

    if (timeout > 2000)
      return 0;
  }

  // wait until high pulse ends
  timeout = 0;
  while (HAL_GPIO_ReadPin(DHT_PORT, DHT_PIN) == GPIO_PIN_SET)
  {
    Delay_us(1);
    timeout++;

    if (timeout > 2000)
      return 0;
  }

  return 1;
}

uint8_t DHT_TryDecode(uint8_t *temp, uint8_t *hum, uint16_t threshold, int8_t shift)
{
  uint8_t data[5] = {0, 0, 0, 0, 0};
  uint8_t i;
  uint8_t byte_index;
  int16_t source_index;
  uint8_t bit_value;
  uint8_t checksum;

  for (i = 0; i < 40; i++)
  {
    source_index = i + shift;

    if (source_index < 0 || source_index >= 40)
      bit_value = 0;
    else
      bit_value = (dht_width[source_index] > threshold) ? 1 : 0;

    byte_index = i / 8;
    data[byte_index] <<= 1;
    data[byte_index] |= bit_value;
  }

  if (data[0] > 100 || data[2] > 80)
    return 0;

  if (data[0] == 0 && data[2] == 0)
    return 0;

  checksum = data[0] + data[1] + data[2] + data[3];

  if (checksum == data[4])
  {
    *hum = data[0];
    *temp = data[2];
    return 1;
  }

  return 0;
}

uint8_t DHT_ReadData(uint8_t *temp, uint8_t *hum)
{
  uint8_t i;
  uint16_t timeout;
  uint16_t high_time;
  uint16_t min_width = 65535;
  uint16_t max_width = 0;
  uint16_t threshold;
  int8_t shift;
  int8_t shift_order[5] = {0, 1, -1, 2, -2};
  uint8_t shift_i;
  uint8_t result = 0;

  for (i = 0; i < 40; i++)
    dht_width[i] = 0;

  DHT_Start();

  __disable_irq();

  if (!DHT_CheckResponse())
    goto finish;

  for (i = 0; i < 40; i++)
  {
    timeout = 0;

    // each bit starts with low level
    while (HAL_GPIO_ReadPin(DHT_PORT, DHT_PIN) == GPIO_PIN_RESET)
    {
      Delay_us(1);
      timeout++;

      if (timeout > 1500)
        goto finish;
    }

    // measure high pulse width
    __HAL_TIM_SET_COUNTER(&htim2, 0);

    while (HAL_GPIO_ReadPin(DHT_PORT, DHT_PIN) == GPIO_PIN_SET)
    {
      high_time = __HAL_TIM_GET_COUNTER(&htim2);

      if (high_time > 1500)
        break;
    }

    dht_width[i] = __HAL_TIM_GET_COUNTER(&htim2);
  }

  // find min and max widths
  for (i = 0; i < 40; i++)
  {
    if (dht_width[i] < min_width)
      min_width = dht_width[i];

    if (dht_width[i] < 1500 && dht_width[i] > max_width)
      max_width = dht_width[i];
  }

  if (max_width <= min_width)
    goto finish;

  threshold = (min_width + max_width) / 2;

  // first try the automatic threshold
  for (shift_i = 0; shift_i < 5; shift_i++)
  {
    shift = shift_order[shift_i];

    if (DHT_TryDecode(temp, hum, threshold, shift))
    {
      result = 1;
      goto finish;
    }
  }

  // then try fixed thresholds for Proteus
  for (threshold = 15; threshold <= 120; threshold += 5)
  {
    for (shift_i = 0; shift_i < 5; shift_i++)
    {
      shift = shift_order[shift_i];

      if (DHT_TryDecode(temp, hum, threshold, shift))
      {
        result = 1;
        goto finish;
      }
    }
  }

finish:
  __enable_irq();

  return result;
}

/* Project functions */

void Fan_SetDuty(uint8_t duty)
{
  uint16_t pwm_value;

  if (duty > 100)
    duty = 100;

  fan_duty = duty;

  pwm_value = (duty * 999) / 100;
  __HAL_TIM_SET_COMPARE(&htim3, TIM_CHANNEL_1, pwm_value);
}

void Control_Update(void)
{
  int16_t diff;

  // heater turns on when temperature is lower than set-point
  if (temperature < temp_setpoint)
    HAL_GPIO_WritePin(HEATER_PORT, HEATER_PIN, GPIO_PIN_SET);
  else
    HAL_GPIO_WritePin(HEATER_PORT, HEATER_PIN, GPIO_PIN_RESET);

  // humidifier turns on when humidity is lower than set-point
  if (humidity < hum_setpoint)
    HAL_GPIO_WritePin(HUMID_PORT, HUMID_PIN, GPIO_PIN_SET);
  else
    HAL_GPIO_WritePin(HUMID_PORT, HUMID_PIN, GPIO_PIN_RESET);

  // fan speed increases when temperature is higher than set-point
  if (temperature > temp_setpoint)
  {
    diff = temperature - temp_setpoint;
    Fan_SetDuty(diff * 5);
  }
  else
  {
    Fan_SetDuty(0);
  }
}

void LCD_Update(void)
{
  char line1[17];
  char line2[17];

  if (mode == 0)
  {
    if (dht_ok)
    {
      // main page shows current and target values
      snprintf(line1, sizeof(line1), "T:%2dC H:%2d%%", temperature, humidity);
      snprintf(line2, sizeof(line2), "ST:%2d SH:%2d", temp_setpoint, hum_setpoint);
    }
    else
    {
      snprintf(line1, sizeof(line1), "DHT11 Error");
      snprintf(line2, sizeof(line2), "Check sensor");
    }
  }
  else if (mode == 1)
  {
    snprintf(line1, sizeof(line1), "Set Temp");
    snprintf(line2, sizeof(line2), "Target: %2d C", temp_setpoint);
  }
  else
  {
    snprintf(line1, sizeof(line1), "Set Humidity");
    snprintf(line2, sizeof(line2), "Target: %2d %%", hum_setpoint);
  }

  LCD_PrintLine(0, line1);
  LCD_PrintLine(1, line2);
}

uint8_t Button_Pressed(GPIO_TypeDef *port, uint16_t pin, uint8_t *last_state)
{
  uint8_t now_state;
  uint8_t pressed = 0;

  now_state = (HAL_GPIO_ReadPin(port, pin) == GPIO_PIN_SET);

  // button is accepted only on rising edge
  if (now_state == 1 && *last_state == 0)
    pressed = 1;

  *last_state = now_state;

  return pressed;
}

/* USER CODE END 0 */

int main(void)
{
  HAL_Init();
  SystemClock_Config();

  MX_GPIO_Init();
  MX_TIM2_Init();
  MX_TIM3_Init();

  /* USER CODE BEGIN 2 */

  HAL_TIM_Base_Start(&htim2);
  HAL_TIM_PWM_Start(&htim3, TIM_CHANNEL_1);

  LCD_Init();

  uint32_t last_dht_time = 0;
  uint32_t last_lcd_time = 0;

  uint8_t up_last = 0;
  uint8_t down_last = 0;
  uint8_t menu_last = 0;

  uint8_t lcd_need_update = 1;

  HAL_Delay(1000);

  // first read from DHT11
  dht_ok = DHT_ReadData(&temperature, &humidity);

  if (dht_ok)
    Control_Update();
  else
  {
    HAL_GPIO_WritePin(HEATER_PORT, HEATER_PIN, GPIO_PIN_RESET);
    HAL_GPIO_WritePin(HUMID_PORT, HUMID_PIN, GPIO_PIN_RESET);
    Fan_SetDuty(0);
  }

  last_dht_time = HAL_GetTick();

  LCD_Update();

  /* USER CODE END 2 */

  while (1)
  {
    /* USER CODE BEGIN WHILE */

    // menu button changes between 3 modes
    if (Button_Pressed(BTN_MENU_PORT, BTN_MENU_PIN, &menu_last))
    {
      mode++;

      if (mode > 2)
        mode = 0;

      lcd_need_update = 1;
    }

    // up button increases target values
    if (Button_Pressed(BTN_UP_PORT, BTN_UP_PIN, &up_last))
    {
      if (mode == 1)
      {
        if (temp_setpoint < 50)
          temp_setpoint++;
      }
      else if (mode == 2)
      {
        if (hum_setpoint < 100)
          hum_setpoint++;
      }

      if (dht_ok)
        Control_Update();

      lcd_need_update = 1;
    }

    // down button decreases target values
    if (Button_Pressed(BTN_DOWN_PORT, BTN_DOWN_PIN, &down_last))
    {
      if (mode == 1)
      {
        if (temp_setpoint > 0)
          temp_setpoint--;
      }
      else if (mode == 2)
      {
        if (hum_setpoint > 0)
          hum_setpoint--;
      }

      if (dht_ok)
        Control_Update();

      lcd_need_update = 1;
    }

    // read DHT11 every 2 seconds
    if (HAL_GetTick() - last_dht_time >= 2000)
    {
      last_dht_time = HAL_GetTick();

      dht_ok = DHT_ReadData(&temperature, &humidity);

      if (dht_ok)
        Control_Update();

      lcd_need_update = 1;
    }

    // update LCD without blocking the main loop
    if (lcd_need_update || (HAL_GetTick() - last_lcd_time >= 500))
    {
      last_lcd_time = HAL_GetTick();
      lcd_need_update = 0;
      LCD_Update();
    }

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
  * @brief TIM3 Initialization Function
  * @param None
  * @retval None
  */
static void MX_TIM3_Init(void)
{
  TIM_ClockConfigTypeDef sClockSourceConfig = {0};
  TIM_MasterConfigTypeDef sMasterConfig = {0};
  TIM_OC_InitTypeDef sConfigOC = {0};

  htim3.Instance = TIM3;
  htim3.Init.Prescaler = 7;
  htim3.Init.CounterMode = TIM_COUNTERMODE_UP;
  htim3.Init.Period = 999;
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

  if (HAL_TIM_PWM_Init(&htim3) != HAL_OK)
  {
    Error_Handler();
  }

  sMasterConfig.MasterOutputTrigger = TIM_TRGO_RESET;
  sMasterConfig.MasterSlaveMode = TIM_MASTERSLAVEMODE_DISABLE;

  if (HAL_TIMEx_MasterConfigSynchronization(&htim3, &sMasterConfig) != HAL_OK)
  {
    Error_Handler();
  }

  sConfigOC.OCMode = TIM_OCMODE_PWM1;
  sConfigOC.Pulse = 0;
  sConfigOC.OCPolarity = TIM_OCPOLARITY_HIGH;
  sConfigOC.OCFastMode = TIM_OCFAST_DISABLE;

  if (HAL_TIM_PWM_ConfigChannel(&htim3, &sConfigOC, TIM_CHANNEL_1) != HAL_OK)
  {
    Error_Handler();
  }

  HAL_TIM_MspPostInit(&htim3);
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

  /* output initial states */
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_2 | GPIO_PIN_3, GPIO_PIN_RESET);
  HAL_GPIO_WritePin(GPIOA, GPIO_PIN_5, GPIO_PIN_SET);

  HAL_GPIO_WritePin(GPIOB, GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 | GPIO_PIN_10
                          | GPIO_PIN_11 | GPIO_PIN_12, GPIO_PIN_RESET);

  /* buttons: UP, DOWN, MENU */
  GPIO_InitStruct.Pin = GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_4;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_PULLDOWN;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /* heater and humidifier LEDs */
  GPIO_InitStruct.Pin = GPIO_PIN_2 | GPIO_PIN_3;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /* DHT11 data pin */
  GPIO_InitStruct.Pin = GPIO_PIN_5;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_OD;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_LOW;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  /* LCD pins */
  GPIO_InitStruct.Pin = GPIO_PIN_0 | GPIO_PIN_1 | GPIO_PIN_2 | GPIO_PIN_10
                          | GPIO_PIN_11 | GPIO_PIN_12;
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
#endif
