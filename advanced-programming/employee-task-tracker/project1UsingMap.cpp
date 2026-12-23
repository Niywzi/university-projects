#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

int first_time_assign(string status){
    if (status=="To Do"){
        return 1;
    }
    return 0;
}

void report_all(int toDo, int onGoing, int done){
    cout << "TODO: " << toDo << endl;
    cout << "ONGOING: " << onGoing << endl;
    cout << "DONE: " << done << endl;
}

void report_ongoing(map<string,vector<string> > tasks){
    vector<pair<string, vector<string> > > sorted_tasks(tasks.begin(), tasks.end());
    sort(sorted_tasks.begin(), sorted_tasks.end(), 
    [](const pair<string, vector<string> >& high, const pair<string, vector<string>>& low) {
        if (high.second[0] == low.second[0]) {
            return high.first < low.first;
        }
        return high.second[0] < low.second[0];}
    );
    for(auto element : sorted_tasks){
        sort(element.second.begin() + 2, element.second.end());;
        if (element.second[1] == "On_Going"){
            cout << element.first << " (" << element.second[0] << "): " ;
            int i=0;
            for (auto name : element.second ){
                i++;
                if (i>2 && i<element.second.size()){
                    cout << name << ", ";
                }  
                else if (i==element.second.size()){
                    cout << name;
                }
            }     
            cout << endl;
        }
    }
}

void report_employee(map<string,vector<string> > employees, map<string,vector<string> > tasks){
    string employee_name;
    cin >> employee_name;
    int done_tasks = 0;
    int num_of_tasks = 0;
    for(auto each_task : employees[employee_name]){
        num_of_tasks++;
        if (tasks[each_task][1] == "Finished"){
            done_tasks++;
        }  
     }
    cout << employee_name <<" has done " << done_tasks << " tasks." << endl; if (num_of_tasks==done_tasks){
        cout << employee_name <<" is currently not working on any tasks." << endl;
        return;
    }
    cout << employee_name <<" is currently working on these tasks:" << endl;
    int i = 0;
    for(auto each_task : employees[employee_name]){
        if (tasks[each_task][1] == "On_Going"){
            i++;
            cout << i << ". " << each_task << endl;
        }  
    }
}


int main(){
    string type;
    int toDo=0, onGoing=0, done=0;
    map<string,vector<string> > tasks;
    map<string,vector<string> > employees;
    while(cin >> type){
        if (type == "add_task") {
            string task_name, priority;
            cin >> task_name >> priority;
            tasks[task_name].push_back(priority);
            tasks[task_name].push_back("To Do");
            toDo++;
        }
        else if (type == "add_employee") {
            string employee_name;
            cin >> employee_name;
            employees[employee_name];
        }
        else if (type == "assign_employee") {
            string task_name, employee_name;
            cin >> task_name >> employee_name;
            int assign_count=first_time_assign(tasks[task_name][1]);
            onGoing += assign_count;
            toDo -= assign_count;
            tasks[task_name].push_back(employee_name);
            tasks[task_name][1] = "On_Going";
            employees[employee_name].push_back(task_name);
        }
         else if (type == "finish_task") {
            string task_name;
            cin >> task_name;
            if(tasks[task_name][1] != "Finished"){
                tasks[task_name][1] = "Finished";
                done++;
                onGoing--;
            }
        }
         else if (type == "report") {
            string report_type;
            cin >> report_type;
            if (report_type == "all"){
                report_all(toDo,onGoing,done);
            }
            else if (report_type == "ongoing"){
                report_ongoing(tasks);
            }
            else if (report_type == "employee"){
                report_employee(employees,tasks);
            }
        }
    }
    return 0;
}