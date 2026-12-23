#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;


class question{
public:
    question() {}
    void set_question_text(string text);
    void set_options(vector<string> opts);
    void set_correct_answer(int answer);
    void set_difficulty(string diff);
    void set_topic(string t);
    friend void write_question(string dataline, question& q);
private:
    string question_text;
    vector<string> options[4];
    int correct_answer;
    string difficulty;
    string topic;
    int answered=0;
    int priority;
};

void question::set_question_text(string text){ question_text = text; }
void question::set_options(vector<string> opts){ options = opts; }
void question::set_correct_answer(int correct){ correct_answer = correct; }
void question::set_difficulty(string diff){ difficulty = diff; }
void question::set_topic(string t){ topic = t; }

void write_question(string dataline, question& q){
    stringstream data(dataline);
    string item;
    string question_text;

    vector<string> opts(4);
    string correct_answer, difficulty, topic;
    string options1, options2, options3, options4;
    
    getline(data, question_text, ',');
    getline(data, opts[0], ',');
    getline(data, opts[1], ',');
    getline(data, opts[2], ',');
    getline(data, opts[3], ',');
    getline(data, item, ',');
    int correct_answer = stoi(item);
    q.set_correct_answer(correct_answer);
    getline(data, difficulty, ',');
    getline(data, topic, ',');

    //char comma;
    
    //data >> q.question_text >> comma >> options1 >> comma >> options2 >> comma >> options3 >> comma >> options4 >> comma >> correct_answer >> comma >> q.difficulty >> comma >> q.topic;
    //q.set_correct_answer(stoi(correct_answer));
    //opts[0] = options1;
    //opts[1] = options2; 
    //opts[2] = options3;
    //opts[3] = options4;
    //q.set_options(opts);
}




class subject_template{
public:
private:
    string subject;
    string difficulty;
    int count;
};
        
class template{
public:
template() {}
private:
    string name;
    vector<subject_template> subjects;
    
};

class test{
public:
    void generate_test();
    
private:
    string name;
    template test_template;
    vector<question> questions;

};
    

class ghalam_UT{
public:
    void read_csv(string path);

    
    void push_question(question q){
        questions.push_back(q);
    }
private:
    vector <template> UT_templates;
    vector <question> questions;
};

void ghalam_UT::read_csv(string path){
    ifstream csv_file(path);
    if(!csv_file.is_open()){
        cout << "not_open" << endl;
        return;
    }
    string dataline;
    getline(csv_file, dataline);
    while(getline(csv_file, dataline)){
        question q;
        write_question(dataline, q);
        this->push_question(q);
    }
    csv_file.close();
}

vector<string> split(string s, char delimiter) {
    vector<string> tokens;
    string token;
    stringstream ss(s);
    while (getline(ss, token, delimiter)) {
        tokens.push_back(token);
    }
    return tokens;
}

vector<string> get_input(){
    vector<string> input;
    string line;
    getline(cin, line);
    vector<string> tokens = split(line, ',');
    for (int i = 0; i < tokens.size(); i++){
        input.push_back(tokens[i]);
    }
    return input;
}

int main(int argc, char* argv[]){
    ghalam_UT ghalam;
    ghalam.read_csv(argv[1]);
}