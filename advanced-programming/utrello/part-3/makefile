CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra -fsanitize=address

# فایل‌های منطق اصلی (CLI)
SRC_DIR = logic
SRC = $(wildcard $(SRC_DIR)/*.cpp)

# فایل‌های سرور
SERVER_DIR = server
SERVER_SRC = $(wildcard $(SERVER_DIR)/*.cpp)

# فایل‌های ابزار کمکی
UTILS_DIR = utils
UTILS_SRC = $(wildcard $(UTILS_DIR)/*.cpp)

HANDLERS_DIR = handlers
HANDLERS_SRC = $(wildcard $(HANDLERS_DIR)/*.cpp)


# ترکیب همه فایل‌ها
ALL_SRC = $(SRC) $(SERVER_SRC) $(UTILS_SRC) $(HANDLERS_SRC) main.cpp
OBJ = $(ALL_SRC:.cpp=.o)

# خروجی
TARGET = UTrello

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^

clean:
	rm -f $(OBJ) $(TARGET)
