#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;

vector<string> split(string s, char delimiter) {
    vector<string> tokens;
    string token;
    stringstream ss(s);
    while (getline(ss, token, delimiter)) {
        tokens.push_back(token);
    }
    return tokens;
}

vector<int> get_inp(){
    vector<int> inp;
    string line;
    getline(cin, line);
    vector<string> tokens = split(line, ' ');
    for (int i = 0; i < tokens.size(); i++){
        inp.push_back(stoi(tokens[i]));
    }
    return inp;
}


void get_menu(int number_of_foods,vector<pair<string, int>>& food_items){
    for(int i = 0; i < number_of_foods; i++){
        string food_name;
        cin >> food_name;
        int price;
        cin >> price;
        food_items.push_back(make_pair(food_name, price));
    }
}

int find_max_purchase(int discount_percentage, int min_order, int max_discount){
    int max_purchase = (100 * max_discount) / discount_percentage * 10/11;
    return max_purchase;
}

void overwrite_vector(vector<pair<string, int>>& best_items, vector<pair<string, int>>& final_best_items, int i ){
    if( i == best_items.size()){
        return;
    }
    final_best_items.push_back(best_items[i]);
    return overwrite_vector(best_items, final_best_items, ++i);
}

void add_food(int check_index, int& total, int& best, int max_purchase, vector<pair<string, int>> food_items, vector<pair<string, int>>& best_items, vector<pair<string, int>>& final_best_items){
    total = total + food_items[check_index].second;
    best_items.push_back(food_items[check_index]);
    if(best < total){
        best = total;
        final_best_items.clear();
        overwrite_vector(best_items, final_best_items, 0);
    }
}

void dont_add_food(int check_index, int& total, vector<pair<string, int>> food_items, vector<pair<string, int>>& best_items){
    total = total - food_items[check_index].second;
    best_items.pop_back();
}

int find_best_items(int check_index, int& total, int& best, int number_of_foods, int max_purchase, vector<pair<string, int>> food_items, vector<pair<string, int>>& best_items, vector<pair<string, int>>& final_best_items){
    int overwrite_was_done = 0;
    if (check_index >= number_of_foods){
        return best;
    }
    else{
        if (total + food_items[check_index].second <= max_purchase){
            add_food(check_index, total, best, max_purchase, food_items, best_items, final_best_items);
            find_best_items(check_index + 1, total, best, number_of_foods, max_purchase, food_items, best_items, final_best_items);
            dont_add_food(check_index, total, food_items, best_items);
            find_best_items(check_index + 1, total, best, number_of_foods, max_purchase, food_items, best_items, final_best_items);
        }
        else{
            find_best_items(check_index + 1, total, best, number_of_foods, max_purchase, food_items, best_items, final_best_items);
        }
    }
    return best;
}

vector<pair<string,int>> call_find_best( int number_of_foods, int max_purchase, vector<pair<string, int>> food_items){
    vector<pair<string, int>> best_items; 
    vector<pair<string, int>> final_best_items;
    int check_index = 0;
    int total = 0;
    int best = 0;
    best = find_best_items(check_index, total, best, number_of_foods, max_purchase, food_items, best_items, final_best_items);
    return final_best_items;
}

bool handle_exception(int max_purchase, int min_order){
    if (max_purchase < min_order){
        cout << "No items can be purchased!" << endl;
        return 1;
    }
    return 0;
}

void print_vector(vector<pair<string, int>> final_best_items){
    
    for(int i = 0; i < final_best_items.size(); i++){
        cout << final_best_items[i].first << endl;;
    }
}

void run_function(int number_of_foods, int discount_percentage, int min_order, int max_discount){
    vector<pair<string, int>> food_items;
    get_menu(number_of_foods,food_items);
    int max_purchase = find_max_purchase(discount_percentage, min_order, max_discount);
    if(handle_exception(max_purchase, min_order)){
        return;
    }
    vector<pair<string, int>> final_best_items = call_find_best(number_of_foods, max_purchase, food_items);
    print_vector(final_best_items);
    return;
}

int main(){
    vector<int> inp = get_inp();
    int number_of_foods = inp[0];
    int discount_percentage = inp[1];
    int min_order = inp[2];
    int max_discount = inp[3];
    run_function(number_of_foods, discount_percentage, min_order, max_discount);
    return 0;
}