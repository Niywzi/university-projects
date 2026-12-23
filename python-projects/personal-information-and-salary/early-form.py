from curses import window
import tkinter
window1=tkinter.Tk()
# window1.config(bg="pink")
window1.title("Personal Info")
window1.geometry("500x500")
label1=tkinter.Label(window1,text="ID:")
label1.grid(row=0,column=0)
textbox1=tkinter.Entry(window1,width=20)
textbox1.grid(row=0,column=1)

label2=tkinter.Label(window1,text="First name:")
label2.grid(row=1,column=0)
textbox2=tkinter.Entry(window1,width=20)
textbox2.grid(row=1,column=1)
label3=tkinter.Label(window1,text="Last name:")
label3.grid(row=2,column=0)
textbox3=tkinter.Entry(window1,width=20)
textbox3.grid(row=2,column=1)
label4=tkinter.Label(window1,text="Age:")
label4.grid(row=3,column=0)
textbox4=tkinter.Entry(window1,width=20)
textbox4.grid(row=3,column=1)
label10=tkinter.Label(window1,text="Gender:")
label10.grid(row=4,column=0)
gender=tkinter.IntVar()
choice1=tkinter.Radiobutton(window1,variable=gender,value=1,text="Male")
choice1.grid(row=4,column=1)
gender=tkinter.StringVar(value="choice1")
choice2=tkinter.Radiobutton(window1,variable=gender,value=2,text="Female")
choice2.grid(row=4,column=2)
label5=tkinter.Label(window1,text="Phone number:")
label5.grid(row=5,column=0)
textbox5=tkinter.Entry(window1,width=20)
textbox5.grid(row=5,column=1)
button1=tkinter.Button(window1,text="Authentication",width=40)
button1.grid(row=20,column=0,columnspan=3)
label6=tkinter.Label(window1,text="Salary:")
label6.grid(row=6,column=0)
textbox6=tkinter.Entry(window1,width=20)
textbox6.grid(row=6,column=1)
label7=tkinter.Label(window1,text="Insurance:")
label7.grid(row=7,column=0)
textbox7=tkinter.Entry(window1,width=20)
textbox7.grid(row=7,column=1)
label8=tkinter.Label(window1,text="Tax:")
label8.grid(row=8,column=0)
textbox8=tkinter.Entry(window1,width=20)
textbox8.grid(row=8,column=1)
label9=tkinter.Label(window1,text="Net salary:")
label9.grid(row=9,column=0)
textbox9=tkinter.Entry(window1,width=20)
textbox9.grid(row=9,column=1)
button2=tkinter.Button(window1,text="Save",width=40)
button2.grid(row=21,column=0,columnspan=3)






















window1.mainloop()