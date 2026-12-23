#include "UTrello.hpp"
#include "magic_values.hpp"
using namespace std;

UTrello::UTrello(shared_ptr<Holidays> holidays) : holidays(holidays), current_user(nullptr) {}


void UTrello::handleInput(istream& input) {
    string line;
    while (getline(input, line)) {
        vector<string> tokens;
        try {
            stringstream ss(line);
            getTokens(ss, tokens);
            if (tokens.empty())
                continue;
            callHandle(tokens);
        } catch (const exception& e) {
            cout << e.what() << endl;
        }
    }
}

void UTrello :: callHandle(vector<string>& tokens) {
    const string& method = tokens[0];
    if (method == POST) {
        handlePost(tokens);
    } else if (method == PUT) {
        handlePut(tokens);
    } else if (method == DELETE) {
        handleDelete(tokens);
    } else if (method == GET) {
        handleGet(tokens);
    } else {
        throw BadRequest();
    }
}
void UTrello::handlePost(const vector<string>& tokens) {
    if (tokens[1] == SIGNUP) {
        all_users.signUp(tokens, current_user);
    } else if (tokens[1] == LOGIN) {
        all_users.logIn(tokens, current_user);
    } else if (tokens[1] == LOGOUT) {
        all_users.logOut(tokens, current_user);
    } else if (tokens[1] == EVENT) {
        denyIfLoggedOut(current_user);
        current_user->addNormalEvent(tokens, holidays);
    } else if (tokens[1] == PERIODIC_EVENT) {
        denyIfLoggedOut(current_user);
        current_user->addPeriodicEvent(tokens, holidays);
    } else if (tokens[1] == TASK) {
        denyIfLoggedOut(current_user);
        current_user->addTask(tokens);
    } else if (tokens[1] == JOIN_EVENT){
        all_users.makeJoinEvent(tokens, current_user, holidays);
    } else if (tokens[1] == CONFIRM_JOIN_EVENT) {
        all_users.confirmJoinEvent(tokens, current_user);
    } else if (tokens[1] == REJECT_JOIN_EVENT) {
        all_users.rejectJoinEvent(tokens, current_user);
    } else {
        throw NotFound();
    }
}

void UTrello::handlePut(const vector<string>& tokens) {
    if (tokens[1] == TASK) {
        denyIfLoggedOut(current_user);
        current_user->editTask(tokens);
    } else {
        throw NotFound();
    }
}

void UTrello::handleDelete(const vector<string>& tokens) {
    if (tokens[1] == TASK) {
        denyIfLoggedOut(current_user);
        current_user->deleteTask(tokens);
    } else {
        throw NotFound();
    }
}

void UTrello::handleGet(const vector<string>& tokens) {
    if (tokens[1] == REPORT) {
        denyIfLoggedOut(current_user);
        current_user->getReport(tokens);
    } else if (tokens[1] == JOIN_EVENT){
        denyIfLoggedOut(current_user);
        current_user->getInvitations(tokens);
    } else {
        throw NotFound();
    }
}
