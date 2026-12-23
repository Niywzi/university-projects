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
void AllUsers::addJointEventForGuests(vector<string> guests, JointEvent* joint_event) {
    int guest_valid=0;
    for (auto& each_user : all_users) {
        for (const auto& guest : guests) {
            if (each_user->getUserName() == guest) {
                guest_valid++;
                each_user->pushJointEvent(joint_event);
            }
        }
    }
    if (guest_valid!=guests.size()){
        throw NotFound();
    }
}
void AllUsers:: makeJoinEvent(vector<string> tokens, User* current_user, shared_ptr<Holidays> holidays) {
    denyIfLoggedOut(current_user);
    checkCountOfTokensForEvent(tokens, 13);
    JointEvent* joint_event = new JointEvent(tokens, joint_event_id, JOIN_EVENT, current_user);
    addJointEventForGuests(joint_event->getGuests(), joint_event);
    current_user->addJointEventAsHost(joint_event, holidays);
    joint_event_id++;
}

void AllUsers::confirmJoinEvent(vector<string> tokens, User* current_user) {
    denyIfLoggedOut(current_user);
    throwIfNotEnoughTokens(tokens, 5);
    int invitation_id = stoi(findInformation(INVITATION_ID, tokens));
    current_user->confirmJoinEventAsGuest(invitation_id);
}

void AllUsers:: rejectJoinEvent(vector<string> tokens, User* current_user) {
    denyIfLoggedOut(current_user);
    throwIfNotEnoughTokens(tokens, 5);
    int invitation_id = stoi(findInformation(INVITATION_ID, tokens));
    current_user->rejectJointEventAsGuest(invitation_id);
    OK();
}