#ifndef Holidays_HPP
#define Holidays_HPP
#include "Date.hpp"
class Holidays{
public:
    void pushHoliday(Date* date);
    bool isHoliday(Date date);
private:
    vector<Date*> holidays;
};
#endif