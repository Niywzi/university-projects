#include "User.hpp"
#include "functions.hpp"
#include "magic_values.hpp"
const Date TODAY(1, 1, 1404);
using namespace std;
string User :: getUserName() {
    return username;
    }
string User::getPassword() {
    return password;
}
void User::pushEvent(Event* event) {
    events.push_back(event);
}
void User ::pushPeriodicEvent(PeriodicEvent* periodic_event) {
    periodic_events.push_back(periodic_event);
    incPeriodicId();
}
void User::pushTask(Task* task) {
    tasks.push_back(task);
}
void User::incNormalId() {
    normal_id++;
}
void User::incPeriodicId() {
    periodic_id++;
}
void User :: incTaskId() {
    task_id++;
}

void User:: checkOverlap(Event* event){
    for (auto& each : events) {
        if (each->isOverlapping(event)) {
            throw OverLap();
        }
    }
}
void User::addNormalEvent(vector<string> tokens, shared_ptr<Holidays> holidays) {
    bool holiday_found = false;
    checkCountOfTokensForEvent(tokens, 11);
    Date event_date = findDateInTokens(DATE, tokens);
    int start_time = stoi(findInformation(START_TIME, tokens));
    int duration = stoi(findInformation(DURATION, tokens));
    string title = findInformation(TITLE, tokens);
    if (duration < 1) { throw BadRequest(); }
    string description = EMPTY_STRING;
    if (tokens.size() == 13) { description = findInformation(DESCRIPTION, tokens); }
    Event* event = new Event(event_date, start_time, duration, title, description, normal_id, NORMAL);
    checkOverlap(event);
    pushEventIfNotHoliday(event, holiday_found, holidays);
    holidayFound(holiday_found);
}

PeriodicEvent* User :: makePeriodicEvent(Date start_date, int start_time, int duration, string title, int id, Date end_date, string type, vector<string> tokens) {
    string description = EMPTY_STRING;
    if (type == DAILY) {
        description = checkCountOfTokensForEvent(tokens, 15);
        DailyEvent* daily_event = new DailyEvent(start_date, start_time, duration, title, description, id, end_date, DAILY);
        return daily_event;
    } else if (type == WEEKLY) {
        description = checkCountOfTokensForEvent(tokens, 17);
        string week_days = findInformation(WEEK_DAYS, tokens);
        WeeklyEvent* weekly_event = new WeeklyEvent(start_date, start_time, duration, title, description, id, end_date, week_days, WEEKLY);
        return weekly_event;
    } else if (type == MONTHLY) {
        description = checkCountOfTokensForEvent(tokens, 17);
        int day = stoi(findInformation(DAY, tokens));
        MonthlyEvent* monthly_event = new MonthlyEvent(start_date, start_time, duration, title, description, id, end_date, day, MONTHLY);
        return monthly_event;
    } else {
        throw BadRequest();
    }
}

void User :: periodicEventCanBeAdded(vector <Event*> periodic_normal_events) {
    for (auto& each : periodic_normal_events) {
        checkOverlap(each);
    }
}
void User::addPeriodicEvent(vector<string> tokens,shared_ptr<Holidays> holidays) {
    bool holiday_found = false;
    Date start_date = findDateInTokens(START_DATE, tokens);
    Date end_date = findDateInTokens(END_DATE, tokens);
    string type = findInformation(TYPE, tokens);
    int start_time = stoi(findInformation(START_TIME, tokens));
    int duration = stoi(findInformation(DURATION, tokens));
    if (duration < 1) { throw BadRequest(); }
    string title = findInformation(TITLE, tokens);
    PeriodicEvent* periodic_event = makePeriodicEvent(start_date, start_time, duration, title, periodic_id, end_date, type, tokens);
    vector<Event*> periodic_normal_events = periodic_event->makeNormalEvents();
    periodicEventCanBeAdded(periodic_normal_events);
    for (auto& each : periodic_normal_events){
        pushEventIfNotHoliday(each, holiday_found, holidays);
    }
    pushPeriodicEvent(periodic_event);
    holidayFound(holiday_found);
}

void User::pushEventIfNotHoliday(Event* event, bool& holiday_found, shared_ptr<Holidays> holidays) {
    if (!holidays->isHoliday(event->getDate())) {
        pushEvent(event);
        incNormalId(); //
    } else {
        holiday_found = true;
    }
}
void User::addTask(vector<string> tokens) {
    checkCountOfTokensForEvent(tokens, 9);
    Task* task = new Task(tokens, task_id);
    pushTask(task);
    incTaskId();
    OK();
}
void User :: deleteTask(vector<string> tokens){
    throwIfNotEnoughTokens(tokens, 5);
    int task_id_to_delete = stoi(findInformation(TASK_ID, tokens));
    for (auto& each_task : tasks) {
        if (each_task->getTaskId() == task_id_to_delete) {
            tasks.erase(remove(tasks.begin(), tasks.end(), each_task), tasks.end());
            OK();
            return;
        }
    }
    throw NotFound();
}
void User::editTask(vector<string> tokens) {
    checkTokensForEditTask(tokens);
    int task_id = stoi(findInformation(TASK_ID, tokens));
    Date new_date = findDateInTokens(DATE, tokens, true);
    string new_description = findInformation(DESCRIPTION, tokens, true);
    string new_title = findInformation(TITLE, tokens, true);
    int new_time = stoi(findInformation(TIME, tokens, true));
    for (auto& each_task : tasks) {
        if (each_task->getTaskId() == task_id) {
            if (!new_date.equals(Date(1, 1, 1))) {
                each_task->setDate(new_date);
            }
            if (new_description != EMPTY_STRING) {
                each_task->setDescription(new_description);
            }
            if (new_title != EMPTY_STRING) {
                each_task->setTitle(new_title);
            }
            if (new_time != -1) {
                each_task->setTime(new_time);
            }
            OK();
            return;
        }
    }
    throw NotFound();
}
void User :: sortEventsForReport(){
    sort(events.begin(), events.end(), [](Event* a, Event* b) {
    if (a->getType() != NORMAL && b->getType() == NORMAL) return true;
    if (a->getType() == NORMAL && b->getType() != NORMAL) return false;
    return a->getId() < b->getId();
    });
}
void User :: sortTasksForReport() {
    sort(tasks.begin(), tasks.end(), [](Task* a, Task* b) {
        if (a->getDeadline() < b->getDeadline()) return true;
        if (b->getDeadline() < a->getDeadline()) return false;
        return a->getTaskId() < b->getTaskId();
    });
}
void User :: prepareReport(vector<string>& tokens) {
    checkTokensForReport(tokens);
    sortEventsForReport();
    sortTasksForReport();
}
void User :: printUserEvents(string type, Date i, int j_hour) {
    for (auto& each_event : events){
        if (each_event->getDate().equals(i) && each_event->getStartTime()==j_hour ) {
            if ((type == EMPTY_STRING || type == PERIODIC_EVENT) && each_event->getType() != NORMAL) {
                each_event->printEvent();
            }
            if((type == EMPTY_STRING || type == EVENT) && each_event->getType()==NORMAL){
                each_event->printEvent();
            }
        }
    }
}
void User :: printUserTasks(string type, Date i, int j_hour) {
    for (auto& each_task : tasks) {
        if (each_task->getDeadline().equals(i) && each_task->getTime()==j_hour ) {
            if(type == EMPTY_STRING || type == TASK) {
                each_task->printTask();
            }
        }
    }
}
void User::getReport(vector<string> tokens){
    prepareReport(tokens);
    Date to_date = findDateInTokens(TO, tokens);
    Date from_date = findDateInTokens(FROM, tokens, true);
    if (from_date.equals(Date(1, 1, 1))) {from_date = TODAY;}
    string type = findInformation(TYPE, tokens, true);
    for (Date i = from_date; !i.equals(to_date.incOneDay()); i = i.incOneDay()){
        for (int j = 0; j<24; j++){
        printUserEvents(type, i, j);
        printUserTasks(type, i, j);}
    }
    if (tasks.empty()&& events.empty()){throw Empty();}
}



