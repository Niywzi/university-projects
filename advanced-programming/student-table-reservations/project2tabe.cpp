#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

struct table {
    int table_id;
    int x;
    int y;
    int capacity;
    string type;
    vector<string> sit_list;
    vector<string> wait_list;  
};

struct student{
    int student_id;
    string name;
    int friend_id;
    int enemy_id;
    int table_id;
    vector<pair<int, int> > table_priority;
};

void read_tables(string path, map<int, table>& tables_map){
    ifstream table_file(path);
    if(!table_file.is_open()){
        cout << "not open" << endl;
        return;
    }
    string dataline;
    getline(table_file, dataline);
    while(getline(table_file, dataline)){
        stringstream data(dataline);
        int id;
        char comma;
        data >> id >> comma >> tables_map[id].x >> comma >> tables_map[id].y >> comma >> tables_map[id].capacity >> comma >> tables_map[id].type;
        tables_map[id].table_id = id;
    }
    table_file.close();
}

void read_students(string path, map<int, student>& students_map){
    ifstream student_file(path);
    if(!student_file.is_open()){
        cout << "not open" << endl;
        return;
    }
    string dataline;
    getline(student_file, dataline);
    while(getline(student_file, dataline)){
        stringstream data(dataline);
        int id;
        char comma;
        data >> id >> comma;        
        getline(data, students_map[id].name, ',');
        data >> students_map[id].friend_id >> comma >> students_map[id].enemy_id;
        students_map[id].student_id = id;
        students_map[id].table_id = -1;
    }
    student_file.close();
}

vector<int> getline_reserve(){
    vector<int> inputs_reserve;
    getline(cin, inputs_reserve);
    return inputs_reserve;
}

int calculate_bonus(int student_id, string type){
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

int calculate_distance_to_enemy(int student_id,map<int, student>& students_map,map<int, table> tables_map){
    int enemy_table_id = students_map[students_map[student_id].enemy_id].table_id;
    if (enemy_table_id != -1){
       return abs(t.second.x - tables_map[enemy_table_id].x) + abs(t.second.y - tables_map[enemy_table_id].y);
    }
    return 0;
}

int calculate_distance_to_friend(int student_id,map<int, student>& students_map,map<int, table> tables_map){
    int friend_table_id = students_map[students_map[student_id].friend_id].table_id;
        if (friend_table_id != -1){
            return abs(t.second.x - tables_map[friend_table_id].x) + abs(t.second.y - tables_map[friend_table_id].y);
        }
    return 0;
}

void calculate_score(int student_id, map<int, student>& students_map, map<int, table> tables_map){
    for(auto t : tables_map){
        int score = 0;
        int bonus = calculate_bonus(student_id, t.second.type);
        int distance_to_enemy = calculate_distance_to_enemy(student_id, students_map, tables_map);
        int distance_to_friend = calculate_distance_to_friend(student_id, students_map, tables_map);
        score = distance_to_enemy - distance_to_friend + bonus;
        students_map[student_id].table_priority.push_back(make_pair(t.first, score));
    }
}

void sort_scores(int student_id, map<int, student>& students_map){
    sort(students_map[student_id].table_priority.begin(), students_map[student_id].table_priority.end(), 
    [](const pair<int, int>& high, const pair<int, int>& low) {
        return high.second > low.second;}
    );
}

void pop_student(vector<string>& sit_list, int student_id, map<int, student>& students_map){
    sit_list.erase(remove(sit_list.begin(), sit_list.end(), students_map[student_id].name), sit_list.end());
}

int replace_friend(vector<string>& wait_list, int student_id, map<int, student>& students_map, map<int, table>& tables_map){
    string friend_name = students_map[students_map[student_id].friend_id].name;
    auto find_friend = find(wait_list.begin(), wait_list.end(), friend_name);
    if (find_friend != wait_list.end()) {
        wait_list.erase(remove(wait_list.begin(), wait_list.end(), friend_name), wait_list.end());
        tables_map[students_map[student_id].table_id].sit_list.push_back(friend_name);
        return 1;
    }
    return 0;
}

int reserve_seat(int student_id, int table_id, map<int, student>& tables_map, map<int, table>& students_map ){
    if (tables_map[table_id].capacity - tables_map[table_id].sit_list.size() > 0){
        tables_map[table_id].sit_list.push_back(students_map[student_id].name);
        students_map[student_id].table_id=table_id;
        return 1;
    }
    else{
        tables_map[table_id].wait_list.push_back(students_map[student_id].name);
        return 0;
    }
}
void print_reserve_state(int reserved_or_not,int table_id, string student_name){
    if (reserved_or_not==1){
        cout << student_name << "sits at table" << table_id;
    }
    cout << student_name << "enters the waiting queue of table" << table_id; 
}

int main(int argc, char* argv[]){
    map<int, table> tables_map; 
    map<int, student> students_map;   
    read_tables(argv[1], tables_map);
    read_students(argv[2], students_map);
    string type;

    while(cin >> type){
        if (type == "show_table_info") {
            int table_id;
            cin >> table_id;
            cout << "Table ID: " << table_id << endl;
            cout << "People at the table: ";
            for(auto s : tables_map[table_id].sit_list){
                cout << s << ", ";
            }   
            cout << endl << "Table remaining capacity: " << tables_map[table_id].capacity - tables_map[table_id].sit_list.size() << endl;
            cout << "Waiting queue length: " << tables_map[table_id].wait_list.size() << endl;
        }
        else if (type == "enter") {
            int student_id;
            cin >> student_id;
            calculate_score(student_id, students_map, tables_map);
            sort_scores(student_id,students_map);
            for (auto t : students_map[student_id].table_priority){
                int remaining_capacity = tables_map[t.first].capacity - tables_map[t.first].sit_list.size();
                cout << "Table " << t.first << " :"<< remaining_capacity << " " << tables_map[t.first].wait_list.size() << endl;
            }
        }
        else if (type == "reserve_table") {
            vector<int> inputs_reserve = getline_reserve();
            int student_id=inputs_reserve[0];
            string student_name=students_map[student_id].name;
            if(inputs_reserve.size()==1){
                int table_id=students_map[student_id].table_priority.first;
                int reserved_or_not =reserve_seat(student_id,table_id, tables_map, students_map);
                print_reserve_state(reserved_or_not,table_id,student_name);
            }
            else if (inputs_reserve.size()==2){
                int table_id inputs_reserve[1];
                int reserved_or_not =reserve_seat(student_id, table_id, tables_map, students_map);
                print_reserve_state(reserved_or_not,table_id,student_name);
            }
            
        }
         else if (type == "exit") {
            int student_id;
            cin >> student_id;
            pop_student(tables_map[students_map[student_id].table_id].sit_list, student_id, students_map);
            int friend_replaced = replace_friend(tables_map[students_map[student_id].table_id].wait_list, student_id, students_map, tables_map);
            if (friend_replaced == 0){
                tables_map[students_map[student_id].table_id].sit_list.push_back(tables_map[students_map[student_id].table_id].wait_list[0]);
                tables_map[students_map[student_id].table_id].wait_list.erase(tables_map[students_map[student_id].table_id].wait_list.begin());
            }
            cout << students_map[student_id].name << " exits!" << endl;
        }
         else if (type == "switch") {
            int student_id;
            cin >> student_id;
            pop_student(tables_map[students_map[student_id].table_id].sit_list, student_id, students_map);
            tables_map[students_map[student_id].table_id].sit_list.push_back(students_map[students_map[student_id].friend_id].name);
            pop_student(tables_map[students_map[students_map[student_id].friend_id].table_id].sit_list, students_map[student_id].friend_id, students_map);
            tables_map[students_map[students_map[student_id].friend_id].table_id].sit_list.push_back(students_map[student_id].name);
            cout << students_map[student_id].name << " switches seats with " << students_map[students_map[student_id].friend_id].name <<"!"<< endl;
        }
        
    }
    return 0;
}
