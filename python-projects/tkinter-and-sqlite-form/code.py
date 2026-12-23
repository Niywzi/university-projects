import tkinter
from tkinter import ttk
from tkinter import messagebox
import sqlite3

def save_to_db():
  connector=sqlite3.connect("information.db")
  cursor=connector.cursor()
  cursor.execute("create table if not exists information(id integer primary key,name text,height real,password text)")
  content_id=int(textbox1.get())
  content_name=textbox2.get()
  content_height=float(textbox3.get())
  content_password=textbox4.get()
  cursor.execute(f"insert into information values({content_id},'{content_name}',{content_height},'{content_password}')")
  connector.commit()

def show_country(event):
  label_country.config(text=country.get())

def show_message():
  messagebox.showinfo("Some Information","abc")

window=tkinter.Tk()
window.geometry("300x500+100+100")
window.title("Sample Form")
window.iconbitmap("1.ico")
window.resizable(0,0)

textbox1=tkinter.Entry(window,width=20,font=("Calibri",15,"bold"))
textbox2=tkinter.Entry(window,width=20,font=("Calibri",15,"bold"))
textbox3=tkinter.Entry(window,width=20,font=("Calibri",15,"bold"))
textbox4=tkinter.Entry(window,width=20,font=("Calibri",15,"bold"),show="*")

btn1=tkinter.Button(window,text="Save",width=20,command=save_to_db)

country=ttk.Combobox(window,values=["Iran","Iraq","Turkey","Russia","US"])

label_country=tkinter.Label(window,font=("Calibri",15,"bold"))

btn2=tkinter.Button(window,text="Show Message",command=show_message)

textbox1.grid(row=0,column=0,padx=5,pady=10)
textbox2.grid(row=1,column=0,padx=5,pady=10)
textbox3.grid(row=2,column=0,padx=5,pady=10)
textbox4.grid(row=3,column=0,padx=5,pady=10)

label_country.grid(row=4,column=0,padx=5,pady=10)

country.grid(row=5,column=0,padx=5,pady=10)
country.bind("<<ComboboxSelected>>",show_country)

def test(event):
  textbox3.focus_set()
textbox2.bind("<Down>",test)

btn1.grid(row=6,column=0,padx=5,pady=10)

btn2.grid(row=7,column=0,padx=5,pady=10)

window.mainloop()