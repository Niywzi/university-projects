#include "handlers.hpp"
#include "../logic/UTrello.hpp"
#include <sstream>
#include <iostream>

extern UTrello* ut_instance;

Response* SignupHandler::callback(Request* req) {
    std::string username = req->getBodyParam("username");
    std::string password = req->getBodyParam("password");

    try {
        std::string command = "POST signup ? username \"" + username + "\" password \"" + password + "\"\n";
        std::istringstream input(command);
        ut_instance->handleInput(input);

        return Response::redirect("/");
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        std::string body = "<html><body><h2>Error: ";
        body += e.what();
        body += "</h2><a href=\"/signup\">Back</a></body></html>";
        res->setBody(body);
        return res;
    }
}

Response* LoginHandler::callback(Request* req) {
    std::string username = req->getBodyParam("username");
    std::string password = req->getBodyParam("password");

    try {
        std::string command = "POST login ? username \"" + username + "\" password \"" + password + "\"\n";
        std::istringstream input(command);
        ut_instance->handleInput(input);

        return Response::redirect("/");
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        std::string body = "<html><body><h2>Error: ";
        body += e.what();
        body += "</h2><a href=\"/login\">Back</a></body></html>";
        res->setBody(body);
        return res;
    }
}

Response* LogoutHandler::callback(Request* req) {
    try {
        std::string command = "POST logout ? \n";
        std::istringstream input(command);
        ut_instance->handleInput(input);

        return Response::redirect("/logout"); // Success case
    } catch (const std::exception& e) {
        std::string err_msg = e.what();
        if (err_msg == "Permission Denied") {
            return Response::redirect("/logout?error=PERMISSION_DENIED"); // <== important
        }

        // Other errors
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody("<html><body><h2>Error: " + std::string(e.what()) + "</h2></body></html>");
        return res;
    }
}



Response* AddTaskHandler::callback(Request* req) {
    try {
        std::string date = req->getBodyParam("date");
        std::string time = req->getBodyParam("time");
        std::string title = req->getBodyParam("title");
        std::string description = req->getBodyParam("description");

        std::string command = "POST task ? date " + date + " time " + time +
                              " title \"" + title + "\"";
        if (!description.empty()) {
            command += " description \"" + description + "\"";
        }
        command += "\n";

        std::istringstream input(command);
        ut_instance->handleInput(input);

        return Response::redirect("/");
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody("<html><body><h2>Error: " + std::string(e.what()) + "</h2><a href=\"/add-task\">Try Again</a></body></html>");
        return res;
    }
}

Response* AddEventHandler::callback(Request* req) {
    try {
        std::string date = req->getBodyParam("date");
        std::string start_time = req->getBodyParam("start_time");
        std::string duration = req->getBodyParam("duration");
        std::string title = req->getBodyParam("title");
        std::string description = req->getBodyParam("description");

        std::string command = "POST event ? date " + date + 
                              " start_time " + start_time + 
                              " duration " + duration +
                              " title \"" + title + "\"" +
                              " description \"" + description + "\"\n";

        std::istringstream input(command);
        ut_instance->handleInput(input);

        return Response::redirect("/");
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody("<html><body><h2>Error: " + std::string(e.what()) + "</h2><a href=\"/add-event\">Try Again</a></body></html>");
        return res;
    }
}

Response* AddPeriodicEventHandler::callback(Request* req) {
    try {
        std::string start_date = req->getBodyParam("start_date");
        std::string end_date = req->getBodyParam("end_date");
        std::string start_time = req->getBodyParam("start_time");
        std::string duration = req->getBodyParam("duration");
        std::string type = req->getBodyParam("type");
        std::string title = req->getBodyParam("title");
        std::string description = req->getBodyParam("description");

        std::string command = "POST periodic_event ? start_date " + start_date +
                              " end_date " + end_date;

        if (type == "Weekly") {
            std::vector<std::string> days = req->getBodyParamList("weekdays");
            for (const auto& day : days) {
                command += " day " + day;
            }
        }
        else if (type == "Monthly") {
            std::string day = req->getBodyParam("month_day");
            command += " day " + day;
        }

        command += " start_time " + start_time +
                   " duration " + duration +
                   " type " + type +
                   " title \"" + title + "\"" +
                   " description \"" + description + "\"\n";

        std::istringstream input(command);
        ut_instance->handleInput(input);

        return Response::redirect("/");
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody("<html><body><h2>Error: " + std::string(e.what()) + "</h2><a href=\"/add-periodic-event\">Try Again</a></body></html>");
        return res;
    }
}

Response* ReportHandler::callback(Request* req) {
    try {
        std::string from = req->getQueryParam("from");
        std::string to = req->getQueryParam("to");
        std::string type = req->getQueryParam("type");
        std::string html = "<html><head><title>Report</title><style>body{font-family:sans-serif;padding:2em;}pre{background:#f2f2f2;padding:1em;border-radius:8px;}</style></head><body><h1>Report</h1>";
        html += "<h3>From:</h3><pre>" + from + "</pre>";
        html += "<h3>To:</h3><pre>" + to + "</pre>";
        html += "<h3>Type:</h3><pre>" + type + "</pre>";
        if (to.empty()) {
            html += "<h2 style='color:red'>Error: To date cannot be empty.</h2><a href=\"/get-report\">Back</a></body></html>";
            Response* res = new Response(Response::Status::badRequest);
            res->setHeader("Content-Type", "text/html");
            res->setBody(html);
            return res;
        }
        std::string command = "GET report ? ";
        if (!from.empty()) {
            command += "from " + from + " ";
        } else {
            command += "from 1404/01/01 ";
        }
        command += "to " + to;
        if (!type.empty()) {
            command += " type " + type;
        }
        command += "\n";
        html += "<h3>DEBUG: Command sent to backend:</h3><pre>" + command + "</pre>";
        std::istringstream input(command);
        std::stringstream buffer;
        std::streambuf* old = std::cout.rdbuf(buffer.rdbuf());
        try {
            ut_instance->handleInput(input);
        } catch (const std::exception& e) {
            std::cout.rdbuf(old);
            html += std::string("<h2 style='color:red'>Error: ") + e.what() + "</h2><a href=\"/get-report\">Back</a></body></html>";
            Response* res = new Response(Response::Status::badRequest);
            res->setHeader("Content-Type", "text/html");
            res->setBody(html);
            return res;
        }
        std::cout.rdbuf(old);
        std::string reportText = buffer.str();
        html += "<h2>Report Output</h2>";
        if (reportText.empty() || reportText.find_first_not_of(" \n\t\r") == std::string::npos) {
            html += "<pre style='text-align:left; background:#fff; border-radius:8px; padding:1em; box-shadow:0 2px 8px #ccc;'>No report data found for the selected range/type.</pre>";
        } else {
            html += "<pre style='text-align:left; background:#fff; border-radius:8px; padding:1em; box-shadow:0 2px 8px #ccc;'>" + reportText + "</pre>";
        }
        html += "<a href=\"/\">Home</a></body></html>";
        Response* res = new Response(Response::Status::ok);
        res->setHeader("Content-Type", "text/html");
        res->setBody(html);
        return res;
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody(std::string("<html><body><h2>Error: ") + e.what() + "</h2><a href=\"/get-report\">Back</a></body></html>");
        return res;
    }
}

Response* AddJointEventHandler::callback(Request* req) {
    try {
        std::string guests = req->getBodyParam("guests");
        std::string date = req->getBodyParam("date");
        std::string start_time = req->getBodyParam("start_time");
        std::string end_time = req->getBodyParam("end_time");
        std::string title = req->getBodyParam("title");
        std::string command = "POST join_event ? guests \"" + guests + "\" date " + date + " start_time " + start_time + " end_time " + end_time + " title \"" + title + "\"\n";
        std::istringstream input(command);
        ut_instance->handleInput(input);
        return Response::redirect("/");
    } catch (const std::exception& e) {
        Response* res = new Response(Response::Status::badRequest);
        res->setHeader("Content-Type", "text/html");
        res->setBody(std::string("<html><body><h2>Error: ") + e.what() + "</h2><a href=\"/add-joint-event\">Try Again</a></body></html>");
        return res;
    }
}