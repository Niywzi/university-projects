#include "AllUsers.hpp"
#include "Event.hpp"
#include "functions.hpp"
using namespace std;
void AllUsers:: pushUser(User* user){
    for (auto& each : all_users) {
        if (each->getUserName() == user->getUserName()) {
            throw BadRequest();
        }
    }
    all_users.push_back(user);
}
void AllUsers::signUp(vector<string> tokens, User*& current_user) {
    denyIfLoggedIn(current_user);
    throwIfNotEnoughTokens(tokens, 7);
    string username = findInformation(USERNAME, tokens);
    string password = findInformation(PASSWORD, tokens);
    User* user = new User(username  ,password);
    pushUser(user);
    current_user = user;
    OK();
}
void AllUsers::logIn(vector<string> tokens, User*& current_user) {
    denyIfLoggedIn(current_user);
    throwIfNotEnoughTokens(tokens, 7);
    string username = findInformation(USERNAME, tokens);
    string password = findInformation(PASSWORD, tokens);
    for (auto& each : all_users) {
        if (each->getUserName() == username) {
            if (each->getPassword() == password) {
                current_user = each;
                OK();
                return;
            } else {
                throw PermissionDenied();
            }
        }
    }
    throw NotFound();
}
void AllUsers::logOut(vector<string> tokens, User*& current_user) {
    throwIfNotEnoughTokens(tokens, 3);
    denyIfLoggedOut(current_user);
    current_user = nullptr;
    OK();
}
