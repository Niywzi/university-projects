#include "Holidays.hpp"
void Holidays::pushHoliday(Date* date){
    holidays.push_back(date);
}
bool Holidays::isHoliday(Date date) {
    for (auto& holiday : holidays) {
        if (holiday->equals(date)) {
            return true;
        }
    }
    return false;
}

    

