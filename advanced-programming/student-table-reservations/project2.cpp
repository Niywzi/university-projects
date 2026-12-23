#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

struct table {
    int Table_ID;
    int x;
    int y;
    int capacity;
    string type;
    vector<string> students;
    vector<string> waitList;
};

struct student{
    int Student_ID;
    string name;
    int Friend_ID;
    int Enemy_ID;
    int Table_ID;
    vector<pair<int, int> > table_priority;
};

void tablesRead(string path, map<int, table>& tables){
    ifstream tableFile(path);

    if(!tableFile.is_open()){
        cout << "not open" << endl;
        return;
    }

    string dataline;
    getline(tableFile, dataline);
    while(getline(tableFile, dataline)){
        stringstream data(dataline);
        int ID;
        char comma;
        data >> ID >> comma >> tables[ID].x >> comma >> tables[ID].y >> comma >> tables[ID].capacity >> comma >> tables[ID].type;
        tables[ID].Table_ID = ID;
    }
    tableFile.close();
}

void studentsRead(string path, map<int,student >& students){
    ifstream studentFile(path);

    if(!studentFile.is_open()){
        cout << "not open" << endl;
        return;
    }

    string dataline;
    getline(studentFile, dataline);
    while(getline(studentFile, dataline)){
        stringstream data(dataline);
        int ID;
        char comma;
        data >> ID >> comma;        
        getline(data, students[ID].name, ',');
        data >> students[ID].Friend_ID >> comma >> students[ID].Enemy_ID;
        students[ID].Student_ID = ID;
    }
    studentFile.close();
}

int calculateBonus(int Student_ID, string type){
    int bonus = 0;
    if (type == "Window"){
        bonus = 6;
    }
    else if (type == "Door"){
        bonus = 4;
    }
    else if (type == "Middle"){
        bonus = 2;
    }
    return bonus;
}

void calculateScore(int Student_ID, map<int,student >&students, map<int, table>tables){
    for(auto t : tables){
        int score = 0;
        int distance_to_enemy = 0;
        int bonus = calculateBonus(Student_ID, t.second.type);
        int enemy_tableID = students[students[Student_ID].Enemy_ID].Table_ID;
        if (enemy_tableID != -1){
            distance_to_enemy = abs(t.second.x - tables[enemy_tableID].x) + abs(t.second.y - tables[enemy_tableID].y);
        }
        int distance_to_friend = 0;
        int friend_tableID = students[students[Student_ID].Friend_ID].Table_ID;
        if (friend_tableID != -1){
            distance_to_enemy = abs(t.second.x - tables[friend_tableID].x) + abs(t.second.y - tables[friend_tableID].y);
        }
        score = distance_to_enemy - distance_to_friend + bonus;
        students[Student_ID].table_priority.push_back(make_pair(t.first, score));
    }
    sort(students[Student_ID].table_priority.begin(), students[Student_ID].table_priority.end(), 
    [](const pair<int, int>& high, const pair<int, int>& low) {
        return high.second > low.second;}
    );
}

void pop_student(vector<string>& students_tableID, int Student_ID,map<int,student >&students){
    students_tableID.erase(remove(students_tableID.begin(), students_tableID.end(), students[Student_ID].name), students_tableID.end());
}

int replace_friend(vector<string>& waitList, int Student_ID ,map<int,student >&students, map<int, table>&tables){
    string friend_name=students[students[Student_ID].Friend_ID].name;
    auto find_friend = find(waitList.begin(), waitList.end() ,friend_name);
    if (find_friend != waitList.end()) {
        waitList.erase(remove(waitList.begin(), waitList.end(), friend_name), waitList.end());
        tables[students[Student_ID].Table_ID].students.push_back(friend_name);
        return 1;
    }
    return 0;
}

int main(int argc, char* argv[]){
    map<int,table > tables; 
    map<int,student > students;   
    tablesRead(argv[1],tables);
    studentsRead(argv[2],students);
    string type;
    /*for(auto s : students) {
        cout << s.second.Student_ID << " ," << s.second.name << " , " <<s.second.Friend_ID <<endl;
    }*/
    while(cin >> type){
        if (type == "show_table_info") {
            int Table_ID;
            cin >> Table_ID;
            cout << "Table ID: " << Table_ID << endl;
            cout << "People at the table: ";
            for(auto s : tables[Table_ID].students){
                cout << s << ", ";
            }   
            cout << endl << "Table remaining capacity: " << tables[Table_ID].capacity - tables[Table_ID].students.size() << endl;
            cout << "Waiting queue length: " << tables[Table_ID].waitList.size() << endl;
        }
        else if (type == "enter") {
            int Student_ID;
            cin >> Student_ID;
            calculateScore(Student_ID, students, tables);
            for (auto t : students[Student_ID].table_priority){
                int remaining_capacity = tables[t.first].capacity - tables[t.first].students.size();
                cout << "Table " << t.first << " :"<< remaining_capacity << " " << tables[t.first].waitList.size() << endl;
            }
        }
        
       /*else if (type == "reserve_table") {
            for(auto t : students[Student_ID].table_priority){
                if (tables[t.first].capacity - tables[t.first].students.size() > 0){
                    tables[t.first].students.push_back(students[Student_ID].name);
                    return;
                }
            }
            tables[students[Student_ID].table_priority[0].first].waitList.push_back(students[Student_ID].name);

        }*/
         else if (type == "exit") {
            int Student_ID;
            cin >> Student_ID;
            pop_student(tables[students[Student_ID].Table_ID].students, Student_ID,students);
            int friendReplaced = replace_friend(tables[students[Student_ID].Table_ID].waitList, Student_ID, students, tables);
            if (friendReplaced == 0){
                tables[students[Student_ID].Table_ID].students.push_back(tables[students[Student_ID].Table_ID].waitList[0]);
                tables[students[Student_ID].Table_ID].waitList.erase(tables[students[Student_ID].Table_ID].waitList.begin());
            }
            cout << students[Student_ID].name << " exits!" << endl;
        }
         else if (type == "switch") {
            int Student_ID;
            cin >> Student_ID;
            pop_student(tables[students[Student_ID].Table_ID].students, Student_ID,students);
            tables[students[Student_ID].Table_ID].students.push_back(students[students[Student_ID].Friend_ID].name);
            pop_student(tables[students[students[Student_ID].Friend_ID].Table_ID].students, students[Student_ID].Friend_ID,students);
            tables[students[students[Student_ID].Friend_ID].Table_ID].students.push_back(students[Student_ID].name);
            cout << students[Student_ID].name << " switches seats with " << students[students[Student_ID].Friend_ID].name <<"!"<< endl;
        }
        
    }
    return 0;
}