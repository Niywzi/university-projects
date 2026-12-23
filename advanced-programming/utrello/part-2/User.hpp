#ifndef USER_HPP
#define USER_HPP
#include "string"
#include "Error.hpp"
#include "JointEvent.hpp"
#include "Task.hpp"
#include <sstream>
#include <iostream>
using namespace std;

class Task;

class User {
public:
    User(string username, string password) : username(username), password(password) {}
    string getUserName();
    string getPassword();
    int getEventsSize() { return events.size(); }
    int getPeriodicEventsSize() { return periodic_events.size(); }
    void addNormalEvent(vector <string> tokens, shared_ptr<Holidays> holidays);
    void addPeriodicEvent(vector <string> tokens,shared_ptr<Holidays> holidays);
    void addTask(vector<string> tokens);
    void getReport(vector<string> tokens);
    void deleteTask(vector<string> tokens);
    void editTask(vector<string> tokens);
    void addJointEventAsHost(JointEvent* joint_event, shared_ptr<Holidays> holidays);
    void pushJointEventIfNotHoliday(JointEvent* joint_event, bool& holiday_found, shared_ptr<Holidays> holidays);
    void pushJointEvent(JointEvent* joint_event);
    void getInvitations(const vector<string>& tokens);
    vector <JointEvent*>& getJointEvents();
    void confirmJoinEventAsGuest(int invitation_id);
    void popJointEvent(JointEvent* joint_event);
    void makeJointEventAnActualEvent(JointEvent* joint_event);
    void rejectJointEventAsGuest(int invitation_id);
private:
    string username;
    string password;
    vector <Event*> events;
    vector <PeriodicEvent*> periodic_events;
    vector <Task*> tasks;
    vector <JointEvent*> joint_events;
    int normal_id = 1;
    int periodic_id = 1;
    int task_id = 1;

    void pushEvent(Event* event);
    void pushPeriodicEvent(PeriodicEvent* periodic_event);
    void pushTask(Task* task);
    PeriodicEvent* makePeriodicEvent(Date start_date, int start_time, int duration, string title, int id, Date end_date, string type, vector<string> tokens);
    void incNormalId();
    void incPeriodicId();
    void incTaskId();
    void checkOverlap(Event* event);
    void checkOverlapWithJointEvents(JointEvent* joint_event);
    void periodicEventCanBeAdded(vector <Event*> periodic_normal_events);
    void pushEventIfNotHoliday(Event* event, bool& holiday_found, shared_ptr<Holidays> holidays);
    void sortEventsForReport();
    void sortTasksForReport();
    void prepareReport(vector<string>& tokens);
    void printUserEvents(string type, Date i, bool& check);
    void printUserTasks(string type, Date i, bool& check);
    void sortJointEvents();

};
#endif