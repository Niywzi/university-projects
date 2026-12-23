#include "Date.hpp"
#include "magic_values.hpp"
#include "iomanip"
using namespace std;
const Date TODAY(1, 1, 1404);
Date::Date(int d, int m, int y)
{
    setDate(d, m, y);
    findDayOfWeek();
}
Date:: Date(string s, char delimiter){
    int slash_pos = s.find(delimiter);
    if (slash_pos == std::string::npos) {
        throw std::invalid_argument("Invalid date string: missing first delimiter");
    }
    std::string d_str = s.substr(0, slash_pos);
    s = s.substr(slash_pos + 1);
    slash_pos = s.find(delimiter);
    if (slash_pos == std::string::npos) {
        throw std::invalid_argument("Invalid date string: missing second delimiter");
    }
    std::string m_str = s.substr(0, slash_pos);
    std::string y_str = s.substr(slash_pos + 1);
    if (d_str.empty() || m_str.empty() || y_str.empty()) {
        throw std::invalid_argument("Invalid date string: empty component");
    }
    int d = stoi(d_str);
    int m = stoi(m_str);
    int y = stoi(y_str);
    if (delimiter == COMMA) {
        setDate(d, m, y);
    }
    else if (delimiter == SLASH) {
        setDate(y, m , d);
    }
    findDayOfWeek();
}

void Date::setDate(int d, int m, int y)
{
    day = d;
    month = m;
    year = y;
}

Date Date::incOneDay(){
    Date nextDate = *this; 
    nextDate.day++;
    if (nextDate.day > 30) {
        nextDate.day = 1;
        nextDate.month++;
        if (nextDate.month > 12) {
            nextDate.month = 1;
            nextDate.year++;
        }
    }
    return nextDate;
}
Date Date::incOneMonth(){
    Date nextDate = *this; 
    nextDate.month++;
    if (nextDate.month > 12) {
        nextDate.month = 1;
        nextDate.year++;
    }
    return nextDate;
}
void Date::printDate()
{
    cout << setfill('0') << setw(4) << year << SLASH << setw(2) << month << SLASH << setw(2) << day ;
}

bool Date::equals(Date d) {
    return day == d.day && month == d.month && year == d.year;
}
bool Date::operator<(Date d) {
    if (year < d.year) return true;
    if (year == d.year && month < d.month) return true;
    if (year == d.year && month == d.month && day < d.day) return true;
    return false;
}

Date strToDate(string s, char delimiter = ',') {
    int slash_pos = s.find(delimiter);
    int d = atoi(s.substr(0, slash_pos).c_str());
    s = s.substr(slash_pos + 1);
    slash_pos = s.find(delimiter);
    int m = atoi(s.substr(0, slash_pos).c_str());
    int y = atoi(s.substr(slash_pos + 1).c_str());
    return Date(d, m, y);
}

int Date::countDaysFromNow(const Date& now = TODAY) {
    int days1 = year * 360 + (month - 1) * 30 + (day);
    int days2 = now.year * 360 + (now.month - 1) * 30 + (now.day);
    return days1 - days2;
}
Date Date:: makeDate(int d){
    Date newDate = *this;
    newDate.day = d;
    newDate.month = month;
    newDate.year = year;
    return newDate;
}
string Date :: findDayOfWeek() {
    int residue = countDaysFromNow(TODAY) % 7;
    if (residue < 0) {
        residue += 7;
    }
    switch (residue) {
        case 0: week_day = FRIDAY; break;
        case 1: week_day = SATURDAY; break;
        case 2: week_day = SUNDAY; break;
        case 3: week_day = MONDAY; break;
        case 4: week_day = TUESDAY; break;
        case 5: week_day = WEDNESDAY; break;
        case 6: week_day = THURSDAY; break;
    }
    return week_day;
}
