CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra -fsanitize=address
SRC = main.cpp Date.cpp Holidays.cpp AllUsers.cpp Event.cpp functions.cpp Task.cpp User.cpp UTrello.cpp JointEvent.cpp
OBJ = $(SRC:.cpp=.o)
TARGET = UTrello

all: $(TARGET)

$(TARGET): $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $^

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
	rm -f $(OBJ) $(TARGET)
