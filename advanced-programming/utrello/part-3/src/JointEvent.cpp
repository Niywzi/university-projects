#include "JointEvent.hpp"
#include "functions.hpp"
#include "magic_values.hpp"
using namespace std;
vector <string> JointEvent::getGuests() {
    return guests;
}

JointEvent::JointEvent(vector<string> tokens, int id, string type, User* host) 
    : Event(findDateInTokens(DATE, tokens), stoi(findInformation(START_TIME, tokens)), stoi(findInformation(END_TIME, tokens))- stoi(findInformation(START_TIME, tokens)), 
            findInformation(TITLE, tokens), checkCountOfTokensForEvent(tokens, 13), id, type), host(host) {
    guests_string = findInformation("guests", tokens);
    splitGuests();
    if (duration < 1) {
        throw BadRequest();
    }
}

void JointEvent :: splitGuests() {
    stringstream ss(guests_string);
    string guest;
    while (getline(ss, guest, ',')) {
        guests.push_back(guest);
    }
    if (guests.empty()) {
        throw BadRequest();
    }
}
User* JointEvent::getHost() {
    return host;
}
vector<User*> JointEvent:: getParticipants(){
    return participants;
}
void JointEvent::printInvitation() {
    cout << id << COLON << SPACE << DOUBLE_QUOTE << title << DOUBLE_QUOTE << SPACE << DASH << SPACE;
    date.printDate();
    cout << SPACE << DASH << SPACE << start_time << SPACE << DASH << SPACE << end_time << endl;
}
bool JointEvent::isHostAParticipant() {
    for (const auto& participant : participants) {
        if (participant->getUserName() == host->getUserName()) {
            return true;
        }
    }
    return false;
}
void JointEvent::pushParticipant(User* user) {
    participants.push_back(user);
}
void JointEvent::printEvent() {
    cout << JOIN_EVENT << SPACE << DOUBLE_QUOTE << title << DOUBLE_QUOTE << SPACE << ON << SPACE;
    date.printDate();
    cout << SPACE << FROM << SPACE << start_time << SPACE << TO << SPACE << end_time << SPACE << HOSTED_BY << SPACE;
    cout << DOUBLE_QUOTE << host->getUserName() << DOUBLE_QUOTE ;
    printDescription(description);
    cout << endl;
}
