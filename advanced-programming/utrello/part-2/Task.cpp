#include "Task.hpp"
#include "string"
#include "vector"
#include "magic_values.hpp"

using namespace std;
Task::Task(vector <string> tokens, int task_id): deadline(1, 1, 1404) {
    description = checkCountOfTokensForEvent(tokens, 9);
    title = findInformation(TITLE, tokens);
    deadline = findDateInTokens(DATE, tokens);
    time = stoi(findInformation(TIME, tokens));
    id = task_id;
}
int Task::getTaskId() {
    return id;
}
void Task::setDate(Date d) {
    deadline = d;
}
void Task::setTime(int t) {
    time = t;
}
void Task::setTitle(string t) {
    title = t;
}
void Task::setDescription(string d) {
    description = d;
}
Date Task::getDeadline() {
    return deadline;
}
void Task::printTask() {
    cout << TASK << SPACE << DOUBLE_QUOTE << title << DOUBLE_QUOTE << SPACE << ON << SPACE;
    deadline.printDate();
    cout << SPACE << AT << SPACE << time;
    printDescription(description);
    cout << endl;
}