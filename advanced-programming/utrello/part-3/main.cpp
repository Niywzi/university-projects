#include <iostream>
#include <string>
#include "server/server.hpp"
#include "handlers/handlers.hpp"
#include "logic/UTrello.hpp"
#include "logic/Holidays.hpp"  // اگر کلاس Holidays هم داری
#include "utils/utilities.hpp" // اگه ابزارهای کمکی نیاز داشتی

// شیء سراسری UTrello (برای استفاده در handler ها)
UTrello* ut_instance = nullptr;

void mapServerPaths(Server& server) {
    // صفحه پیش‌فرض خطا
    server.setNotFoundErrPage("static/404.html");

    // صفحات نمایشی استاتیک
    server.get("/", new ShowPage("static/home.html"));
    server.get("/signup", new ShowPage("static/signup.html"));
    server.get("/login", new ShowPage("static/login.html"));
    server.get("/add-task", new ShowPage("static/add_task.html"));
    server.get("/add-event", new ShowPage("static/add_event.html"));
    server.get("/add-periodic-event", new ShowPage("static/add_periodic_event.html"));
    server.get("/logout", new ShowPage("static/logout.html"));
    server.get("/get-report", new ShowPage("static/get_report.html"));
    server.get("/add-joint-event", new ShowPage("static/add_joint_event.html"));




    // آدرس‌های فایل و مدیا (اختیاری)
    server.get("/home.png", new ShowImage("static/home.png"));
    server.get("/music/moonlight.mp3", new ShowFile("static/moonlight.mp3", "audio/mpeg"));

    // مسیرهای POST (عملیات)
    server.post("/signup", new SignupHandler());
    server.post("/login", new LoginHandler());
    server.post("/add-task", new AddTaskHandler());
    server.post("/add-event", new AddEventHandler());
    server.post("/add-periodic-event", new AddPeriodicEventHandler());
    server.post("/logout", new LogoutHandler());
    server.post("/get-report", new ReportHandler());
    server.post("/add-joint-event", new AddJointEventHandler());


    // ادامه مسیرها بعداً اضافه می‌شن: login, task, event, ...
}

int main(int argc, char* argv[]) {
    try {
        // مشخص کردن پورت از طریق آرگومان یا مقدار پیش‌فرض
        int port = argc > 1 ? std::stoi(argv[2]) : 5000;

        // ساخت شیء UTrello با پارامترهای اولیه (مثل تعطیلات یا فایل CSV)
        std::shared_ptr<Holidays> holidays = readCSVFile(argv[1]); // اگر نیاز باشه
        ut_instance = new UTrello(holidays);

        // ایجاد سرور
        Server server(port);

        // ثبت مسیرها
        mapServerPaths(server);

        // اجرای سرور
        std::cout << "Server running on port: " << port << std::endl;
        server.run();
    }
    catch (const std::invalid_argument& e) {
        std::cerr << "Invalid port: " << e.what() << std::endl;
    }
    catch (const Server::Exception& e) {
        std::cerr << "Server error: " << e.getMessage() << std::endl;
    }

    // پاک‌سازی در پایان
    delete ut_instance;
    return 0;
}
