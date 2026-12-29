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

/* USER CODE BEGIN PTD */

// BMP180 calibration data
typedef struct
{
  int16_t AC1;
  int16_t AC2;
  int16_t AC3;
  uint16_t AC4;
  uint16_t AC5;
  uint16_t AC6;
  int16_t B1;
  int16_t B2;
  int16_t MB;
  int16_t MC;
  int16_t MD;
} BMP180_Calib_t;

/* USER CODE END PTD */

/* USER CODE BEGIN PD */

#define I2C_PORT           GPIOB
#define I2C_SCL_PIN        GPIO_PIN_6
#define I2C_SDA_PIN        GPIO_PIN_7

#define BMP180_WRITE_ADDR  0xEE
#define BMP180_READ_ADDR   0xEF

#define BMP180_CHIP_ID_REG 0xD0
#define BMP180_REG_CONTROL 0xF4
#define BMP180_REG_RESULT  0xF6

#define BMP180_CMD_TEMP    0x2E
#define BMP180_CMD_PRESS   0x34

#define BMP180_OSS         0
#define SEA_LEVEL_PA       101325L

/* USER CODE END PD */

/* USER CODE BEGIN PM */

/* USER CODE END PM */

I2C_HandleTypeDef hi2c1;
UART_HandleTypeDef huart1;

/* USER CODE BEGIN PV */

BMP180_Calib_t bmp;
uint8_t bmp_ok = 0;

/* USER CODE END PV */

void SystemClock_Config(void);
static void MX_GPIO_Init(void);
static void MX_I2C1_Init(void);
static void MX_USART1_UART_Init(void);

/* USER CODE BEGIN PFP */

void Error_Handler(void);

static void UART_SendString(char *str);

static void SoftI2C_Init(void);
static void SoftI2C_Delay(void);
static void SCL_High(void);
static void SCL_Low(void);
static void SDA_High(void);
static void SDA_Low(void);
static uint8_t SDA_Read(void);
static void SoftI2C_Start(void);
static void SoftI2C_Stop(void);
static uint8_t SoftI2C_WriteByte(uint8_t data);
static uint8_t SoftI2C_ReadByte(uint8_t ack);

static uint8_t BMP180_ReadBytes(uint8_t reg, uint8_t *data, uint16_t len);
static uint8_t BMP180_WriteByte(uint8_t reg, uint8_t data);
static int16_t BMP180_ReadS16(uint8_t reg);
static uint16_t BMP180_ReadU16(uint8_t reg);

static uint8_t BMP180_Init(void);
static uint8_t BMP180_ReadRawTemperature(int32_t *UT);
static uint8_t BMP180_ReadRawPressure(int32_t *UP);
static uint8_t BMP180_ReadData(int32_t *temperature_x10, int32_t *pressure_pa);

/* USER CODE END PFP */

/* USER CODE BEGIN 0 */

// sends text to Virtual Terminal
static void UART_SendString(char *str)
{
  HAL_UART_Transmit(&huart1, (uint8_t*)str, strlen(str), 1000);
}

// small delay for software I2C
static void SoftI2C_Delay(void)
{
  for (volatile int i = 0; i < 600; i++)
  {
  }
}

// releases SCL with pull-up
static void SCL_High(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  GPIO_InitStruct.Pin = I2C_SCL_PIN;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_PULLUP;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
  HAL_GPIO_Init(I2C_PORT, &GPIO_InitStruct);

  SoftI2C_Delay();
}

// pulls SCL low
static void SCL_Low(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  GPIO_InitStruct.Pin = I2C_SCL_PIN;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_OD;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
  HAL_GPIO_Init(I2C_PORT, &GPIO_InitStruct);

  HAL_GPIO_WritePin(I2C_PORT, I2C_SCL_PIN, GPIO_PIN_RESET);
  SoftI2C_Delay();
}

// releases SDA with pull-up
static void SDA_High(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  GPIO_InitStruct.Pin = I2C_SDA_PIN;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_PULLUP;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
  HAL_GPIO_Init(I2C_PORT, &GPIO_InitStruct);

  SoftI2C_Delay();
}

// pulls SDA low
static void SDA_Low(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  GPIO_InitStruct.Pin = I2C_SDA_PIN;
  GPIO_InitStruct.Mode = GPIO_MODE_OUTPUT_OD;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
  HAL_GPIO_Init(I2C_PORT, &GPIO_InitStruct);

  HAL_GPIO_WritePin(I2C_PORT, I2C_SDA_PIN, GPIO_PIN_RESET);
  SoftI2C_Delay();
}

// reads SDA
static uint8_t SDA_Read(void)
{
  SDA_High();

  if (HAL_GPIO_ReadPin(I2C_PORT, I2C_SDA_PIN) == GPIO_PIN_SET)
  {
    return 1;
  }

  return 0;
}

// initializes software I2C pins
static void SoftI2C_Init(void)
{
  __HAL_RCC_GPIOB_CLK_ENABLE();

  SDA_High();
  SCL_High();
  HAL_Delay(10);
}

// creates I2C start condition
static void SoftI2C_Start(void)
{
  SDA_High();
  SCL_High();
  SDA_Low();
  SCL_Low();
}

// creates I2C stop condition
static void SoftI2C_Stop(void)
{
  SDA_Low();
  SCL_High();
  SDA_High();
}

// writes one byte
static uint8_t SoftI2C_WriteByte(uint8_t data)
{
  uint8_t ack;

  for (int i = 0; i < 8; i++)
  {
    if (data & 0x80)
    {
      SDA_High();
    }
    else
    {
      SDA_Low();
    }

    SCL_High();
    SCL_Low();

    data <<= 1;
  }

  SDA_High();
  SCL_High();

  ack = (SDA_Read() == 0) ? 1 : 0;

  SCL_Low();

  return ack;
}

// reads one byte
static uint8_t SoftI2C_ReadByte(uint8_t ack)
{
  uint8_t data = 0;

  SDA_High();

  for (int i = 0; i < 8; i++)
  {
    data <<= 1;

    SCL_High();

    if (HAL_GPIO_ReadPin(I2C_PORT, I2C_SDA_PIN) == GPIO_PIN_SET)
    {
      data |= 1;
    }

    SCL_Low();
  }

  if (ack)
  {
    SDA_Low();
  }
  else
  {
    SDA_High();
  }

  SCL_High();
  SCL_Low();

  SDA_High();

  return data;
}

// reads bytes from BMP180
static uint8_t BMP180_ReadBytes(uint8_t reg, uint8_t *data, uint16_t len)
{
  SoftI2C_Start();

  SoftI2C_WriteByte(BMP180_WRITE_ADDR);
  SoftI2C_WriteByte(reg);

  SoftI2C_Start();

  SoftI2C_WriteByte(BMP180_READ_ADDR);

  for (uint16_t i = 0; i < len; i++)
  {
    if (i < len - 1)
    {
      data[i] = SoftI2C_ReadByte(1);
    }
    else
    {
      data[i] = SoftI2C_ReadByte(0);
    }
  }

  SoftI2C_Stop();

  return 1;
}

// writes one byte to BMP180
static uint8_t BMP180_WriteByte(uint8_t reg, uint8_t data)
{
  SoftI2C_Start();

  SoftI2C_WriteByte(BMP180_WRITE_ADDR);
  SoftI2C_WriteByte(reg);
  SoftI2C_WriteByte(data);

  SoftI2C_Stop();

  return 1;
}

// reads signed 16-bit calibration value
static int16_t BMP180_ReadS16(uint8_t reg)
{
  uint8_t data[2];

  BMP180_ReadBytes(reg, data, 2);

  return (int16_t)((data[0] << 8) | data[1]);
}

// reads unsigned 16-bit calibration value
static uint16_t BMP180_ReadU16(uint8_t reg)
{
  uint8_t data[2];

  BMP180_ReadBytes(reg, data, 2);

  return (uint16_t)((data[0] << 8) | data[1]);
}

// checks BMP180 and reads calibration values
static uint8_t BMP180_Init(void)
{
  uint8_t chip_id = 0;
  char msg[80];

  BMP180_ReadBytes(BMP180_CHIP_ID_REG, &chip_id, 1);

  snprintf(msg, sizeof(msg), "BMP180 Chip ID = 0x%02X\r\n", chip_id);
  UART_SendString(msg);

  if (chip_id != 0x55)
  {
    UART_SendString("Wrong BMP180 chip ID.\r\n");
    return 0;
  }

  bmp.AC1 = BMP180_ReadS16(0xAA);
  bmp.AC2 = BMP180_ReadS16(0xAC);
  bmp.AC3 = BMP180_ReadS16(0xAE);
  bmp.AC4 = BMP180_ReadU16(0xB0);
  bmp.AC5 = BMP180_ReadU16(0xB2);
  bmp.AC6 = BMP180_ReadU16(0xB4);
  bmp.B1  = BMP180_ReadS16(0xB6);
  bmp.B2  = BMP180_ReadS16(0xB8);
  bmp.MB  = BMP180_ReadS16(0xBA);
  bmp.MC  = BMP180_ReadS16(0xBC);
  bmp.MD  = BMP180_ReadS16(0xBE);

  return 1;
}

// reads raw temperature
static uint8_t BMP180_ReadRawTemperature(int32_t *UT)
{
  uint8_t data[2];

  BMP180_WriteByte(BMP180_REG_CONTROL, BMP180_CMD_TEMP);

  HAL_Delay(5);

  BMP180_ReadBytes(BMP180_REG_RESULT, data, 2);

  *UT = (int32_t)((data[0] << 8) | data[1]);

  return 1;
}

// reads raw pressure
static uint8_t BMP180_ReadRawPressure(int32_t *UP)
{
  uint8_t data[3];
  uint8_t cmd = BMP180_CMD_PRESS + (BMP180_OSS << 6);

  BMP180_WriteByte(BMP180_REG_CONTROL, cmd);

  HAL_Delay(8);

  BMP180_ReadBytes(BMP180_REG_RESULT, data, 3);

  *UP = (((int32_t)data[0] << 16) |
         ((int32_t)data[1] << 8) |
         data[2]) >> (8 - BMP180_OSS);

  return 1;
}

// calculates temperature and pressure
static uint8_t BMP180_ReadData(int32_t *temperature_x10, int32_t *pressure_pa)
{
  int32_t UT;
  int32_t UP;

  BMP180_ReadRawTemperature(&UT);
  BMP180_ReadRawPressure(&UP);

  int32_t X1, X2, X3;
  int32_t B3, B5, B6;
  uint32_t B4;
  int64_t B7;
  int32_t p;

  // temperature calculation
  X1 = ((UT - (int32_t)bmp.AC6) * (int32_t)bmp.AC5) >> 15;

  if ((X1 + bmp.MD) == 0)
  {
    return 0;
  }

  X2 = ((int32_t)bmp.MC << 11) / (X1 + bmp.MD);
  B5 = X1 + X2;

  *temperature_x10 = (B5 + 8) >> 4;

  // pressure calculation
  B6 = B5 - 4000;

  X1 = ((int32_t)bmp.B2 * ((B6 * B6) >> 12)) >> 11;
  X2 = ((int32_t)bmp.AC2 * B6) >> 11;
  X3 = X1 + X2;

  B3 = (((((int32_t)bmp.AC1 * 4 + X3) << BMP180_OSS) + 2) >> 2);

  X1 = ((int32_t)bmp.AC3 * B6) >> 13;
  X2 = ((int32_t)bmp.B1 * ((B6 * B6) >> 12)) >> 16;
  X3 = ((X1 + X2) + 2) >> 2;

  B4 = ((uint32_t)bmp.AC4 * (uint32_t)(X3 + 32768)) >> 15;

  if (B4 == 0)
  {
    return 0;
  }

  B7 = ((int64_t)UP - B3) * (50000 >> BMP180_OSS);

  if (B7 < 0x80000000)
  {
    p = (int32_t)((B7 * 2) / B4);
  }
  else
  {
    p = (int32_t)((B7 / B4) * 2);
  }

  X1 = (p >> 8) * (p >> 8);
  X1 = (X1 * 3038) >> 16;
  X2 = (-7357 * p) >> 16;

  p = p + ((X1 + X2 + 3791) >> 4);

  *pressure_pa = p;

  return 1;
}

/* USER CODE END 0 */

int main(void)
{
  HAL_Init();

  SystemClock_Config();

  MX_GPIO_Init();
  MX_USART1_UART_Init();

  SoftI2C_Init();

  HAL_Delay(100);

  UART_SendString("Program Started\r\n");
  UART_SendString("Software I2C Started\r\n");
  UART_SendString("BMP180 Test Started\r\n");

  bmp_ok = BMP180_Init();

  if (bmp_ok)
  {
    UART_SendString("BMP180 initialized successfully.\r\n");
  }
  else
  {
    UART_SendString("BMP180 not found! Program will keep trying.\r\n");
  }

  while (1)
  {
    int32_t temp_x10 = 0;
    int32_t pressure_pa = 0;
    char msg[160];

    if (!bmp_ok)
    {
      bmp_ok = BMP180_Init();

      if (bmp_ok)
      {
        UART_SendString("BMP180 initialized successfully.\r\n");
      }
      else
      {
        UART_SendString("BMP180 still not found.\r\n");
      }

      HAL_Delay(2000);
      continue;
    }

    if (BMP180_ReadData(&temp_x10, &pressure_pa))
    {
      int32_t pressure_hpa = pressure_pa / 100;

      // simplified barometric altitude calculation
      // near sea level, pressure changes about 12 Pa per meter
      int64_t pressure_diff = (int64_t)SEA_LEVEL_PA - (int64_t)pressure_pa;
      int32_t altitude_m = (int32_t)(pressure_diff / 12);

      int32_t temp_int = temp_x10 / 10;
      int32_t temp_frac = temp_x10 % 10;

      if (temp_frac < 0)
      {
        temp_frac = -temp_frac;
      }

      snprintf(msg, sizeof(msg),
               "Temp:%ld.%ld C |Pressure:%ld hPa | Estimated Altitude:%ld m\r\n",
               (long)temp_int,
               (long)temp_frac,
               (long)pressure_hpa,
               (long)altitude_m);

      UART_SendString(msg);

      if (temp_x10 > 400)
      {
        UART_SendString("WARNING!\r\n");
      }
    }
    else
    {
      UART_SendString("Sensor read error!\r\n");
      bmp_ok = 0;
    }

    HAL_Delay(1000);
  }
}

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

static void MX_I2C1_Init(void)
{
  // Hardware I2C is not used in this version
}

static void MX_USART1_UART_Init(void)
{
  __HAL_RCC_USART1_CLK_ENABLE();

  huart1.Instance = USART1;
  huart1.Init.BaudRate = 9600;
  huart1.Init.WordLength = UART_WORDLENGTH_8B;
  huart1.Init.StopBits = UART_STOPBITS_1;
  huart1.Init.Parity = UART_PARITY_NONE;
  huart1.Init.Mode = UART_MODE_TX_RX;
  huart1.Init.HwFlowCtl = UART_HWCONTROL_NONE;
  huart1.Init.OverSampling = UART_OVERSAMPLING_16;

  if (HAL_UART_Init(&huart1) != HAL_OK)
  {
    Error_Handler();
  }
}

static void MX_GPIO_Init(void)
{
  GPIO_InitTypeDef GPIO_InitStruct = {0};

  __HAL_RCC_GPIOA_CLK_ENABLE();
  __HAL_RCC_GPIOB_CLK_ENABLE();
  __HAL_RCC_AFIO_CLK_ENABLE();

  __HAL_AFIO_REMAP_SWJ_NOJTAG();

  // PA9 as USART1_TX
  GPIO_InitStruct.Pin = GPIO_PIN_9;
  GPIO_InitStruct.Mode = GPIO_MODE_AF_PP;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);

  // PA10 as USART1_RX
  GPIO_InitStruct.Pin = GPIO_PIN_10;
  GPIO_InitStruct.Mode = GPIO_MODE_INPUT;
  GPIO_InitStruct.Pull = GPIO_NOPULL;
  GPIO_InitStruct.Speed = GPIO_SPEED_FREQ_HIGH;
  HAL_GPIO_Init(GPIOA, &GPIO_InitStruct);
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
