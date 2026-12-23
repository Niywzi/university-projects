#ifndef HANDLERS_HPP_INCLUDE
#define HANDLERS_HPP_INCLUDE

#include <string>
#include "../server/server.hpp"
#include "../logic/UTrello.hpp"  // به منطق پروژه متصل می‌شویم

class SignupHandler : public RequestHandler {
public:
    Response* callback(Request* req) override;
};
class LoginHandler : public RequestHandler {
public:
    Response* callback(Request* req) override;
};
class LogoutHandler : public RequestHandler {
public:
    Response* callback(Request* req) override;
};

class AddTaskHandler : public RequestHandler {
public:
    Response* callback(Request* req);
};
class AddEventHandler : public RequestHandler {
public:
    Response* callback(Request* req);
};
class AddPeriodicEventHandler : public RequestHandler {
public:
    Response* callback(Request* req);
};
class AddJointEventHandler : public RequestHandler {
public:
    Response* callback(Request* req) override;
};
class ReportHandler : public RequestHandler {
public:
    Response* callback(Request* req) override;
};

#endif // HANDLERS_HPP_INCLUDE
