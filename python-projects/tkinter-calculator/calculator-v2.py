import tkinter

def show_numbers(num):
    content=monitor.get()
    content+=num
    monitor.delete(0,tkinter.END)
    monitor.insert(0,content)

def define_opeator(op):
    global operator
    operator=op
    global number1
    number1=float(monitor.get())
    monitor.delete(0,tkinter.END)

def show_result():
    global number2
    number2=float(monitor.get())
    monitor.delete(0,tkinter.END)
    if operator=="+":
        result=number1+number2
    elif operator=="-":
        result=number1-number2
    elif operator=="*":
        result=number1*number2
    elif operator=="/":
        result=number1/number2
    monitor.insert(0,result)

def clear_screen():
    monitor.delete(0,tkinter.END)
    global number1
    number1=None
    global number2
    number2=None

calculator=tkinter.Tk()
calculator.title("Calculator")

# Create Elements
monitor=tkinter.Entry(calculator,width=22,font=("Calibri",35))
btn_0=tkinter.Button(calculator,text="0",width=10,font=("Calibri",30),command=lambda:show_numbers(btn_0.cget("text")),border=1,padx=5)
btn_1=tkinter.Button(calculator,text="1",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_1.cget("text")),border=1)
btn_2=tkinter.Button(calculator,text="2",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_2.cget("text")),border=1)
btn_3=tkinter.Button(calculator,text="3",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_3.cget("text")),border=1)
btn_4=tkinter.Button(calculator,text="4",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_4.cget("text")),border=1)
btn_5=tkinter.Button(calculator,text="5",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_5.cget("text")),border=1)
btn_6=tkinter.Button(calculator,text="6",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_6.cget("text")),border=1)
btn_7=tkinter.Button(calculator,text="7",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_7.cget("text")),border=1)
btn_8=tkinter.Button(calculator,text="8",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_8.cget("text")),border=1)
btn_9=tkinter.Button(calculator,text="9",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_9.cget("text")),border=1)
btn_equal=tkinter.Button(calculator,text="=",width=5,font=("Calibri",30),command=show_result,border=1)
btn_add=tkinter.Button(calculator,text="+",width=5,font=("Calibri",30),command=lambda:define_opeator(btn_add.cget("text")),border=1)
btn_subtract=tkinter.Button(calculator,text="-",width=5,font=("Calibri",30),command=lambda:define_opeator(btn_subtract.cget("text")),border=1)
btn_multiply=tkinter.Button(calculator,text="*",width=5,font=("Calibri",30),command=lambda:define_opeator(btn_multiply.cget("text")),border=1)
btn_divide=tkinter.Button(calculator,text="/",width=5,font=("Calibri",30),command=lambda:define_opeator(btn_divide.cget("text")),border=1)
btn_dot=tkinter.Button(calculator,text=".",width=5,font=("Calibri",30),command=lambda:show_numbers(btn_dot.cget("text")),border=1,height=2,pady=19)
btn_clear=tkinter.Button(calculator,text="C",width=5,font=("Calibri",30),command=clear_screen,border=1,height=2,pady=19)


# Locate Elements
monitor.grid(row=0,column=0,columnspan=5)
btn_0.grid(row=4,column=0,columnspan=2)
btn_1.grid(row=3,column=0)
btn_2.grid(row=3,column=1)
btn_3.grid(row=3,column=2)
btn_4.grid(row=2,column=0)
btn_5.grid(row=2,column=1)
btn_6.grid(row=2,column=2)
btn_7.grid(row=1,column=0)
btn_8.grid(row=1,column=1)
btn_9.grid(row=1,column=2)
btn_equal.grid(row=4,column=2)
btn_add.grid(row=1,column=3)
btn_subtract.grid(row=2,column=3)
btn_multiply.grid(row=3,column=3)
btn_divide.grid(row=4,column=3)
btn_dot.grid(row=1,column=4,rowspan=2)
btn_clear.grid(row=3,column=4,rowspan=2)

calculator.mainloop()