#ifndef EVENT_HPP
#define EVENT_HPP  
#include <string>
#include "Date.hpp"
class User;

using namespace std;
class Event{
public:
    Event(Date date, int start_time, int duration, string title, string description, int id, string type)
        : date(date), start_time(start_time), duration(duration), title(title), description(description), id(id), type(type) {calculateEndTime();}
    void calculateEndTime();
    Date getDate();
    int getStartTime();
    int getEndTime();
    bool isOverlapping(Event* other);
    string getType();
    int getId();
    virtual void printEvent();
    int getPriority();
protected:
    Date date;
    int start_time;
    int duration;
    int end_time;
    string title;
    string description;
    int id;
    string type;
};


class PeriodicEvent : public Event {
public:
    PeriodicEvent(Date start_date, int start_time, int duration, string title, string description, int id, Date end_date, string type)
        : Event(start_date, start_time, duration, title, description, id, type), end_date(end_date) {}
    Date getEndDate();
    virtual vector<Event*> makeNormalEvents() = 0;
private:
    Date end_date;
};
class DailyEvent : public PeriodicEvent {
public:
    DailyEvent(Date start_date, int start_time, int duration, string title, string description, int id, Date end_date, string type)
        : PeriodicEvent(start_date, start_time, duration, title, description, id, end_date, type) {}
    virtual vector<Event*> makeNormalEvents() override;
};
class WeeklyEvent : public PeriodicEvent {
public:
    WeeklyEvent(Date start_date, int start_time, int duration, string title, string description, int id, Date end_date, string week_days_string, string type)
        : PeriodicEvent(start_date, start_time, duration, title, description, id, end_date, type), week_days_string(week_days_string) {splitWeekDays();}
    virtual vector<Event*> makeNormalEvents() override ;
    void splitWeekDays();
    vector<string> getWeekDays();
private:
    string week_days_string;
    vector<string> week_days;
};
class MonthlyEvent : public PeriodicEvent {
public:
    MonthlyEvent(Date start_date, int start_time, int duration, string title, string description, int id, Date end_date, int day, string type)   
        : PeriodicEvent(start_date, start_time, duration, title, description, id, end_date, type), day(day) {}
    virtual vector<Event*> makeNormalEvents() override ;
private:
    int day;
};

#endif