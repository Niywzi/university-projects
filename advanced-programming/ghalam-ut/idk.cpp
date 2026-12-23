#include <iostream>
#include <vector>
#include <string>
#include <fstream>
#include <sstream>
using namespace std;

class question {
public:
    question();
    question(const string& csv_line);
    void display() const;

    string question_text;
    vector<string> options;
    char correct_answer;
};

class ghalam_UT {
public:
    void read_from_csv(const string& filename);
    void display_all() const;

    vector<question> questions;
};

// === question class method definitions ===

question::question() = default;

question::question(const string& csv_line) {
    stringstream ss(csv_line);
    string item;

    getline(ss, question_text, ',');
    for (int i = 0; i < 4; ++i) {
        getline(ss, item, ',');
        options.push_back(item);
    }
    getline(ss, item, ',');
    correct_answer = item.empty() ? ' ' : item[0];
}

void question::display() const {
    cout << "Question: " << question_text << endl;
    char opt_label = 'A';
    for (const auto& opt : options) {
        cout << "  " << opt_label++ << ") " << opt << endl;
    }
    cout << "Correct Answer: " << correct_answer << endl;
}

// === ghalam_UT class method definitions ===

void ghalam_UT::read_from_csv(const string& filename) {
    ifstream file(filename);
    if (!file.is_open()) {
        cerr << "Failed to open file: " << filename << endl;
        return;
    }

    string line;
    while (getline(file, line)) {
        if (line.empty()) continue;
        question q(line);
        questions.push_back(q);
    }

    file.close();
}

void ghalam_UT::display_all() const {
    for (const auto& q : questions) {
        q.display();
        cout << "----------------------" << endl;
    }
}

// === Main Function ===

int main() {
    ghalam_UT quiz;
    string filename = "questions
