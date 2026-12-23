#ifndef DATE_HPP
#define DATE_HPP
#include <iostream>
#include <sstream>
#include <vector>
#include <string>
#include <map>
#include <cstdlib>
#include <set>
#include <algorithm>
#include <fstream>
#include "Error.hpp"
using namespace std;                                                          

class Date {
public:
    Date(int d, int m, int y);
    Date(string date, char delimiter);
    void setDate(int d, int m, int y);
    void printDate();
    Date incOneDay();
    Date incOneMonth();
    bool equals(Date d);
    bool operator<(Date d);
    int countDaysFromNow(const Date& now);
    string findDayOfWeek();
    Date makeDate(int d);

private:
    int day;
    int month;
    int year;
    string week_day;
};
#endif


