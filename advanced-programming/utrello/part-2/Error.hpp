#ifndef ERROR_HPP
#define ERROR_HPP
#include <stdexcept>
#include <iostream>
#include "magic_values.hpp"
using namespace std;


class BadRequest : public invalid_argument {
public:
    BadRequest() : invalid_argument(BAD_REQUEST_MSG) {}
};
class NotFound : public runtime_error {
public:
    NotFound() : runtime_error(NOT_FOUND_MSG) {}
};
class Empty : public runtime_error {
public:
    Empty() : runtime_error(EMPTY_MSG) {}
};
class PermissionDenied : public runtime_error {
public:
    PermissionDenied() : runtime_error(PERMISSION_DENIED_MSG) {}
};
class OverLap : public runtime_error {
public:
    OverLap() : runtime_error(OVERLAP_MSG) {}
};
#endif