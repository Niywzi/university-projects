#ifndef TASK_HPP
#define TASK_HPP
#include <iostream>
#include <sstream>
#include <vector>
#include <string>
#include <map>
#include <cstdlib>
#include <set>
#include <algorithm>
#include "Error.hpp"
#include "Date.hpp"
#include "functions.hpp"

using namespace std;      
class Task {
public:
    Task(vector<string> tokens, int task_id);
    int getTaskId();
    void setDate(Date d);
    void setTime(int t);
    void setTitle(string t);
    void setDescription(string d);
    Date getDeadline();
    void printTask();
    int getTime(){ return time; }
    
private:
    Date deadline;
    int time;
    string title;
    string description;
    int id;
}; 
#endif