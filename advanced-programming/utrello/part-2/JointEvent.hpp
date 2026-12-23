#ifndef JOINT_EVENT_H
#define JOINT_EVENT_H
#include "Event.hpp"

class JointEvent : public Event {
public: 
    JointEvent(vector <string> tokens, int id, string type, User* host );
    vector<string> getGuests();
    User* getHost();
    void printInvitation();
    vector<User*> getParticipants();
    bool isHostAParticipant();
    void pushParticipant(User* user);
    virtual void printEvent();
private: 
    User* host;
    string guests_string;
    vector <string> guests;
    vector <User*> participants;
    void splitGuests();

};
#endif
