CXX = g++
CXXFLAGS = -std=c++20 -Wall -Wextra

SRCS = main.cpp \
       Question.cpp\
       Subject_template.cpp \
       Test.cpp \
       topic.cpp \
       Ghalam_UT.cpp\
       Print.cpp \


OBJS = $(SRCS:.cpp=.o)
TARGET = ghalamUt

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $<

clean:
	rm -f $(OBJS) $(TARGET)
