#ifndef TOPIC_H
#define TOPIC_H
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
#include <string>
using namespace std;
class topic{
public:
    float calculateScore();
    int getBlank() const { return blank; }
    int getCorrect() const { return correct; }
    int getIncorrect() const { return incorrect; }
    void addData(int bla, int co, int inco);
    void setName(string n) { name = n; }
    string getName() const { return name; }
private:
    string name;
    int blank = 0;
    int correct = 0;
    int incorrect = 0;
    float score = 0;
};
#endif