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
void User:: checkOverlapWithJointEvents(JointEvent* joint_event) {
    for (auto& each : joint_events) {
        if (each->isOverlapping(joint_event)) {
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
        incNormalId(); 
    } else {
        holiday_found = true;
    }
}
void User :: pushJointEvent(JointEvent* joint_event) {
    joint_events.push_back(joint_event);
}
void User:: pushJointEventIfNotHoliday(JointEvent* joint_event, bool& holiday_found, shared_ptr<Holidays> holidays) {
    if (!holidays->isHoliday(joint_event->getDate())) {
        pushJointEvent(joint_event);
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

void User::sortEventsForReport() {
    sort(events.begin(), events.end(), [](Event* a, Event* b) {
        int prio_a = a->getPriority();
        int prio_b = b->getPriority();
        if (prio_a != prio_b) return prio_a < prio_b;
        return a->getId() < b->getId();
    });
}

void User :: sortTasksForReport() {
    sort(tasks.begin(), tasks.end(), [](Task* a, Task* b) {
        if (a->getDeadline() < b->getDeadline()) return true;
        if (b->getDeadline() < a->getDeadline()) return false;
        if (a->getTime() < b->getTime()) return true;
        if (b->getTime() < a->getTime()) return false;
        return a->getTaskId() < b->getTaskId();
    });
}
void User :: prepareReport(vector<string>& tokens) {
    checkTokensForReport(tokens);
    sortEventsForReport();
    sortTasksForReport();
}

void User :: printUserEvents(string type, Date i, bool& check) {
    if (events.empty()) { throw Empty(); }
    for (auto& each_event : events){
        if (each_event->getDate().equals(i)) {
            if ((type == EMPTY_STRING || type == JOIN_EVENT) && each_event->getType() == JOIN_EVENT) {
                check = 1;
                each_event->printEvent();
            }
            if ((type == EMPTY_STRING || type == PERIODIC_EVENT) && each_event->getType() != NORMAL && each_event->getType() != JOIN_EVENT) {
                each_event->printEvent();
                check = 1;
            }
            if((type == EMPTY_STRING || type == EVENT) && each_event->getType()==NORMAL){
                each_event->printEvent();
                check = 1;
            }
        }
    }
}
void User :: printUserTasks(string type, Date i, bool& check) {
    for (auto& each_task : tasks) {
        if (each_task->getDeadline().equals(i)) {
            if(type == EMPTY_STRING || type == TASK) {
                each_task->printTask();
                check = 1;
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
    bool check = 0;
    for (Date i = from_date; !i.equals(to_date.incOneDay()); i = i.incOneDay()){
        printUserEvents(type, i, check);
        printUserTasks(type, i, check);
    }
    if(!check)
        throw Empty();
}

void User::addJointEventAsHost(JointEvent* joint_event, shared_ptr<Holidays> holidays) {
    bool holiday_found = false;
    checkOverlap(joint_event);
    checkOverlapWithJointEvents(joint_event);
    pushJointEventIfNotHoliday(joint_event, holiday_found, holidays);
    popJointEvent(joint_event);
    holidayFound(holiday_found);
}
void User::sortJointEvents() {
    sort(joint_events.begin(), joint_events.end(), [](JointEvent* a, JointEvent* b) {
        return a->getId() < b->getId();
    });
}

void User::getInvitations(const vector<string>& tokens) {
    throwIfNotEnoughTokens(tokens, 3);
    if (joint_events.empty()) {
        throw Empty();
    }
    sortJointEvents();
    for (auto& each : joint_events) {
        if (username != each->getHost()->getUserName()) {
            each->printInvitation();
        }
    }  
}
vector<JointEvent*>& User::getJointEvents() {
    return joint_events;
}
void User::popJointEvent(JointEvent* joint_event) {
    joint_events.erase(remove(joint_events.begin(), joint_events.end(), joint_event), joint_events.end());
}
void User :: makeJointEventAnActualEvent(JointEvent* joint_event) {
    pushEvent(joint_event);
    popJointEvent(joint_event);
    joint_event->pushParticipant(this);
}
void User :: confirmJoinEventAsGuest(int invitation_id) {
    for (auto& each : joint_events) {
        if (each->getId() == invitation_id  && each->getHost()->getUserName() != username) {
            for (auto& each_event : events) {if (each_event->isOverlapping(each)) {popJointEvent(each);throw OverLap();}}
            if(!each->isHostAParticipant()) {
                each->getHost()->makeJointEventAnActualEvent(each);
            }
            makeJointEventAnActualEvent(each);
            OK();
            return;
        } 
    }
    throw NotFound();
}
void User :: rejectJointEventAsGuest(int invitation_id) {
    for (auto& each : joint_events) {
        if (each->getId() == invitation_id && each->getHost()->getUserName() != username) {
            popJointEvent(each);
            return;
        }
    }
    throw NotFound();
}