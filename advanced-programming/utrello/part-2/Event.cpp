#include "Event.hpp"
#include "functions.hpp"
using namespace std;

int Event::getStartTime() {
    return start_time;
}
int Event::getEndTime() {
    return end_time;
}
Date Event::getDate() {
    return date;
}
int Event::getId() {
    return id;
}
bool Event::isOverlapping(Event* other) {
    if (date.equals(other->getDate())) {
        return !(getEndTime() <= other->getStartTime() || other->getEndTime() <= getStartTime());
    }
    return false;
}
void Event::calculateEndTime() {
    end_time = start_time + duration;
}

string Event::getType()  {
    return type;
}
Date PeriodicEvent::getEndDate() {
    return end_date;
}

vector<Event*> DailyEvent::makeNormalEvents() {
    vector<Event*> normal_events;
    for (Date i = getDate(); !i.equals(getEndDate().incOneDay()) ; i = i.incOneDay()) {
        Event* normal_event = new Event(i, start_time, duration, title, description, id, DAILY);
        normal_events.push_back(normal_event);
    }
    return normal_events;
}
vector<Event*> MonthlyEvent::makeNormalEvents(){
    vector<Event*> normal_events;
    Date i= getDate();
    i=i.makeDate(day);
    for (; i< (getEndDate().incOneDay()) ; i = i.incOneMonth()) {
        Event* normal_event = new Event(i, start_time, duration, title, description, id, MONTHLY);
        normal_events.push_back(normal_event);
    }
    return normal_events;
}
void WeeklyEvent::splitWeekDays() {
    stringstream ss(week_days_string);
    string day;
    while (getline(ss, day, ',')) {
        week_days.push_back(day);
    }
    if (week_days.empty()) {
        throw BadRequest();
    }
    for (auto& each : week_days) {
        if (each != SATURDAY && each != SUNDAY && each != MONDAY && each != TUESDAY && each != WEDNESDAY && each != THURSDAY && each != FRIDAY) {
            throw BadRequest();
        }
    }
}
vector<string> WeeklyEvent::getWeekDays() {
    return week_days;
}
vector<Event*> WeeklyEvent :: makeNormalEvents(){
    vector<Event*> normal_events;
    Date i = getDate();
    for (; i < getEndDate().incOneDay(); i = i.incOneDay()) {
        string day_of_week_i = i.findDayOfWeek();
        for (const auto& each_week_day : week_days) {
            if (day_of_week_i == each_week_day) {
                Event* normal_event = new Event(i, start_time, duration, title, description, id, WEEKLY);
                normal_events.push_back(normal_event);
            }
        }
    }
    return normal_events;
}
void Event::printEvent(){
    if (type == NORMAL) 
        cout << EVENT << SPACE << DOUBLE_QUOTE;
    else 
        cout << PERIODIC_EVENT << SPACE << DOUBLE_QUOTE;
    cout << title << DOUBLE_QUOTE << SPACE << ON << SPACE;
    date.printDate();
    cout << SPACE << FROM << SPACE << start_time << SPACE << FOR << SPACE << duration << SPACE << HOURS;
    if (type != NORMAL) {
        cout << SPACE << type ;
    }
    printDescription(description);
    cout << endl;
}

int Event::getPriority() {
    if (type == NORMAL) {
        return 3;
    } else if (type != NORMAL && type != JOIN_EVENT) {
        return 2;
    } else if (type == JOIN_EVENT) {
        return 1;
    }
    return 4;
}

