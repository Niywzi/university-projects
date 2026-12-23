#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

struct person {
    int age;
    int eidy;
    int wealth;
};

int find_ferfermooy(vector<person> &people, int number_of_people, int i, int ferfermuy_index) {
    if (i == number_of_people)
        return ferfermuy_index;
    if (people[i].age > people[ferfermuy_index].age) {
        ferfermuy_index = i;
    }
    return find_ferfermooy(people, number_of_people, ++i, ferfermuy_index);
}

int find_oldest_left(vector<person> &people, int number_of_people, int starting_point, int i, int oldest_left_index) {
    if(starting_point == 0)
        return -1;
    if(i<0)
        return oldest_left_index;
    if (people[i].age == -1) {
        if(i == starting_point -1)
            return -1;
        return oldest_left_index;
    }
    else if (people[i].age > people[oldest_left_index].age) {
        oldest_left_index = i;
    }
    return find_oldest_left(people, number_of_people, starting_point, --i, oldest_left_index);
}

int find_oldest_right(vector<person> &people, int number_of_people, int starting_point,  int i, int oldest_right_index) {
    if(starting_point +1 == number_of_people )
        return -1;
    if(i>= number_of_people)
        return oldest_right_index;
    if (people[i].age == -1) {
        if(i == starting_point + 1)
            return -1;
        return oldest_right_index;
    }
    else if (people[i].age > people[oldest_right_index].age) {
        oldest_right_index = i;
    }
    return find_oldest_right(people, number_of_people, starting_point, ++i, oldest_right_index);
}
void calculate_eidy(vector<person> &people, int number_of_people, int starting_point) {
    //cout << "starting_point: " << starting_point << endl;
    people[starting_point].age = -1;
    int amount_of_eidy = people[starting_point].eidy;
    int oldest_left_index = find_oldest_left(people, number_of_people, starting_point, starting_point - 1,  starting_point-1);
    int oldest_right_index = find_oldest_right(people, number_of_people, starting_point, starting_point + 1, starting_point + 1 );

    if (oldest_left_index == -1 && oldest_right_index == -1) {
        people[starting_point].wealth += amount_of_eidy;
        return;
    }
    else if (oldest_left_index != -1 && oldest_right_index != -1){
        people[oldest_right_index].wealth += amount_of_eidy/2; 
        people[oldest_left_index].wealth += amount_of_eidy/2;
        calculate_eidy(people, number_of_people, oldest_left_index);
        calculate_eidy(people, number_of_people, oldest_right_index);
        return;
    }
    else if (oldest_left_index == -1) {
        people[oldest_right_index].wealth += amount_of_eidy;
        calculate_eidy(people, number_of_people, oldest_right_index);
        return;
    }
    else if (oldest_right_index == -1) {
        people[oldest_left_index].wealth += amount_of_eidy;
        calculate_eidy(people, number_of_people, oldest_left_index);
        return;
    }
    }

int main(){
    int number_of_people;
    int age_input;
    int eidy_input;
    cin >> number_of_people;
    vector<person> people(number_of_people);
    for (int i = 0; i < number_of_people; i++) {
        cin >> age_input ;
        people[i].age = age_input;
    }
    for (int i = 0; i < number_of_people; i++) {
        cin >> eidy_input ;
        people[i].eidy = eidy_input;
        people[i].wealth = 0;
    }
    int starting_point=find_ferfermooy(people, number_of_people, 0 , 0);
    calculate_eidy(people, number_of_people, starting_point);
    for (int i = 0; i < number_of_people; i++) {
        cout << people[i].wealth << " ";
    }
    cout << endl;
    return 0;
}

