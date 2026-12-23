
import tkinter
from tkinter import ttk
from tkinter import messagebox
import sqlite3
window=tkinter.Tk()
window.title("Personal Information")
window.geometry("600x300")
def net_salary():
    global netSalary
    netSalary=floatSalary-((floatInsurance+floatTax)/100*floatSalary)
    tnet.config(state="normal")
    tnet.delete(0,tkinter.END)
    tnet.config(state="disabled")
    tnet.config(state="normal")
    tnet.insert(0,netSalary)
    tnet.config(state="disabled")
def data_base():
    connector=sqlite3.connect("project.db")
    cursor =connector.cursor()
    cursor.execute("create table if not exists Personal_Information(Name text, Family Name text, Gender text, Country text, Age integer, weight real, Height real, Salary real, Tax real, insurance real, Net Salary real, Password text )")
    content_name = name
    content_surname = family
    if gender.get() == 1:
        content_gender = "Male"
    else:
        content_gender = "Female" 
    content_country = country
    content_age =int(floatAge)
    content_weight=floatWeight
    content_height=floatHeight
    content_salary=floatSalary
    content_tax=floatTax
    content_insurance=floatInsurance
    content_netsalary=netSalary
    content_password=password
    cursor.execute(f"insert into Personal_Information values('{content_name}','{content_surname}','{content_gender}','{content_country}',{content_age},{content_weight},{content_height},{content_salary},{content_tax},{content_insurance},{content_netsalary},'{content_password}')")
    connector.commit()   
def delete():
    tname.delete(0,tkinter.END)
    tfamily.delete(0,tkinter.END)
    gender.set(1)
    tcountry.delete(0,tkinter.END)
    tage.delete(0,tkinter.END)
    tweight.delete(0,tkinter.END)
    theight.delete(0,tkinter.END)
    tsalary.delete(0,tkinter.END)
    ttax.delete(0,tkinter.END)
    tinsurance.delete(0,tkinter.END)
    tnet.config(state="normal")
    tnet.delete(0,tkinter.END)
    tnet.config(state="disabled")
    tpass.delete(0,tkinter.END)
    trepass.delete(0,tkinter.END)
    confirm.set(0)
    bsubmit['state'] = tkinter.DISABLED
def submit():
    # def show_submit():
    #     if confirm.get()==1:
    #         bsubmit=tkinter.Button(window,text="Submit",width=40,state="normal",command=show_submit)
    #         bsubmit.grid(row=10,column=0,columnspan=8)
    #     else:
    #         bsubmit=tkinter.Button(window,text="Submit",width=40,state="disabled")
    #         bsubmit.grid(row=10,column=0,columnspan=8)
    # show_submit()
    windowError=tkinter.Tk()
    windowError.title("Error")
    windowError.geometry("300x400")
    check=True
    global name
    name=tname.get()
    if len(name)==0:
        noname=tkinter.Label(windowError,text="Please enter your name.")
        noname.grid(row=0,column=0)
        check=False
    else:
        if all(x.isalpha() or x.isspace() for x in name):
            pass
        else:
            ename=tkinter.Label(windowError,text="Name can only include letters and space.")
            ename.grid(row=10,column=0)
            check=False
    global family
    family=tfamily.get()
    if len(family)==0:
        nofamily=tkinter.Label(windowError,text="Please enter your last name.")
        nofamily.grid(row=20,column=0)

        check=False
    else:
        if all(x.isalpha() or x.isspace() for x in family):
            pass
        else:
            efamily=tkinter.Label(windowError,text="Family name can only include letters and space.")
            efamily.grid(row=30,column=0)
            check=False
    global country
    country=tcountry.get()
    if len(country)==0:
        nocountry=tkinter.Label(windowError,text="Please enter your country.")
        nocountry.grid(row=33,column=0)
        check=False
    else:
        if country.isalpha():
            pass
        else:
            ecountry=tkinter.Label(windowError,text="Country should be a word.")
            ecountry.grid(row=36,column=0)
            check=False
    age=tage.get()
    if len(age)==0:
        noage=tkinter.Label(windowError,text="Please enter your age.")
        noage.grid(row=40,column=0)
        check=False
    else:
        if age.isnumeric():
            global floatAge
            floatAge=float(age)
            if floatAge%1!=0 or floatAge<=0:
                efloatAge=tkinter.Label(windowError,text="Age should be a Natural number.")
                efloatAge.grid(row=50,column=0)
                check=False
        else:
            eage=tkinter.Label(windowError,text="Age should be a natural number.")
            eage.grid(row=60,column=0)
            check=False

    # if len(weight)==0:
    #     noweight=tkinter.Label(windowError,text="Please enter your weight.")
    #     noname.grid(row=70,column=0)
    #     check=False
    # else:
    #     if weight.isnumeric():
    #         floatWeight=float(weight)
    #         if floatWeight<=0:
    #             efloatWeight=tkinter.Label(windowError,text="Weight should be a Positive number.")
    #             efloatWeight.grid(row=80,column=0)
    #             check=False
    #     else:
    #         eweight=tkinter.Label(windowError,text="Weight should be a number.")
    #         eweight.grid(row=90,column=0)
    #         check=False
    weight=tweight.get()
    print (weight)
    try:
        global floatWeight
        floatWeight=float(weight)
    except ValueError:
        if weight == '':
            noWeight=tkinter.Label(windowError,text="Please enter your Weight.")
            noWeight.grid(row=70,column=0)
            check=False
        else:    
            noWeight=tkinter.Label(windowError,text="Please enter your Weight correctly.")
            noWeight.grid(row=70,column=0)
            check=False
    else:
        if int(floatWeight)<=0:
            efloatWeight=tkinter.Label(windowError,text="Weight should be a Positive number.")
            efloatWeight.grid(row=80,column=0)
            check=False
    height=theight.get()            
    try:
        global floatHeight
        floatHeight=float(theight.get())
    except ValueError:
        if height == '':
            noHeight=tkinter.Label(windowError,text="Please enter your Height.")
            noHeight.grid(row=90,column=0)
            check=False
        else:
            noHeight=tkinter.Label(windowError,text="Please enter your height correctly.")
            noHeight.grid(row=90,column=0)
            check=False
    else:
        if int(floatHeight)<=0:
            efloatHeight=tkinter.Label(windowError,text="Height should be a Positive number.")
            efloatHeight.grid(row=100,column=0)
            check=False
        elif floatHeight>2.5:
            e2floatHeight=tkinter.Label(windowError,text="Height should be in meter and less than '2.5'.")
            e2floatHeight.grid(row=110,column=0)
            check=False

    salary=tsalary.get()
    try:
        global floatSalary
        floatSalary=float(salary)
    except ValueError:
        if salary == '':
            noSalary=tkinter.Label(windowError,text="Please enter your Salary.")
            noSalary.grid(row=120,column=0)
            check=False
        else:        
            noSalary=tkinter.Label(windowError,text="Please enter your Salary correctly.")
            noSalary.grid(row=120,column=0)
            check=False
    else:
        if int(floatSalary)<0:
            efloatSalary=tkinter.Label(windowError,text="Salary should be a Positive number.")
            efloatSalary.grid(row=130,column=0)
            check=False    
    tax=ttax.get()
    try:
        global floatTax
        floatTax=float(tax)
    except ValueError:
        if tax == '':
            noTax=tkinter.Label(windowError,text="Please enter your Tax.")
            noTax.grid(row=140,column=0)
            check=False
        else:        
            eTax=tkinter.Label(windowError,text="Please enter your Tax correctly.")
            eTax.grid(row=140,column=0)
            check=False
    else:
        if int(floatTax)<0 :
            efloatTax=tkinter.Label(windowError,text="Tax should be a Positive number.")
            efloatTax.grid(row=150,column=0)
            check=False  
        if int(floatTax)>100 :
            efloatTax=tkinter.Label(windowError,text="Tax should be less than 100%.")
            efloatTax.grid(row=160,column=0)
            check=False 
    insurance=tinsurance.get()
    try:
        global floatInsurance
        floatInsurance=float(insurance)
    except ValueError:
        if insurance == '':
            noInsurance=tkinter.Label(windowError,text="Please enter your Insurance.")
            noInsurance.grid(row=170,column=0)
            check=False
        else:
            noInsurance=tkinter.Label(windowError,text="Please enter your Insurance correctly.")
            noInsurance.grid(row=170,column=0)
            check=False
    else:
        if int(floatInsurance)<0 :
            efloatInsurance=tkinter.Label(windowError,text="Insurance should be a Positive number.")
            efloatInsurance.grid(row=180,column=0)
            check=False  
        if int(floatInsurance)>100 :
            efloatInsurance=tkinter.Label(windowError,text="Insurance should be less than 100%.")
            efloatInsurance.grid(row=190,column=0)
            check=False 
        if floatInsurance+floatTax>100:
            eMoreThan100=tkinter.Label(windowError,text="The sum of Tax and Insurance\nshould be less than 100%.")
            eMoreThan100.grid(row=200,column=0)
            check=False

    global password
    password=tpass.get()
    repass=trepass.get()
    if len(password)==0 or len(repass)==0:
        nopassword=tkinter.Label(windowError,text="Please enter your password twice.")
        nopassword.grid(row=210,column=0)
        check=False
    elif password!=repass:
        epass=tkinter.Label(windowError,text="Passwords do not match.")
        epass.grid(row=220,column=0)
        check=False
    if check == True:
        windowError.title("Done!")
        windowError.geometry("300x50")
        success=tkinter.Label(windowError,text="The information has been saved successfully.")
        success.grid(row=0,column=0)
        net_salary()
        data_base()
        delete()


    windowError.mainloop()   


        
    
lname=tkinter.Label(window,text="Full Name:")
lname.grid(row=0,column=0)
tname=tkinter.Entry(window,width=20)
tname.grid(row=0,column=1,columnspan=2)

tfamily=tkinter.Entry(window,width=20)
tfamily.grid(row=0,column=3,columnspan=2)

lgender=tkinter.Label(window,text="Gender:")
lgender.grid(row=1,column=0)
gender=tkinter.IntVar()
gender.set(1)

choice1=tkinter.Radiobutton(window,text="Male",variable=gender,value=1)
choice2=tkinter.Radiobutton(window,text="Female",variable=gender,value=2)

lcountry=tkinter.Label(window,text="Country:")
lcountry.grid(row=1,column=3)
tcountry=ttk.Combobox(window,values=["Iran","USA","Russia","Canada","Karaj"],width=15)
tcountry.grid(row=1,column=4,columnspan=2)

choice1.grid(row=1,column=1)
choice2.grid(row=1,column=2)

lage=tkinter.Label(window,text="Age:")
lage.grid(row=3,column=0)
tage=tkinter.Entry(window,width=10)
tage.grid(row=3,column=1)

lweight=tkinter.Label(window,text="Weight:")
lweight.grid(row=3,column=2)
tweight=tkinter.Entry(window,width=10)
tweight.grid(row=3,column=3)


lheight=tkinter.Label(window,text="Height:")
lheight.grid(row=3,column=4)
theight=tkinter.Entry(window,width=10)
theight.grid(row=3,column=5)
# height=int(theight.get())


lsalary=tkinter.Label(window,text="Salary:")
lsalary.grid(row=4,column=0)
tsalary=tkinter.Entry(window,width=10)
tsalary.grid(row=4,column=1)
# salary=int(tsalary.get())


ltax=tkinter.Label(window,text="Tax:")
ltax.grid(row=4,column=2)
ttax=tkinter.Entry(window,width=10)
ttax.grid(row=4,column=3)
# tax=int(ttax.get())


linsurance=tkinter.Label(window,text="Insurance")
linsurance.grid(row=4,column=4)
tinsurance=tkinter.Entry(window,width=10)
tinsurance.grid(row=4,column=5)
# insurance=int(tinsurance.get())

lnet=tkinter.Label(window,text="Net Salary:")
lnet.grid(row=5,column=0)
tnet=tkinter.Entry(window,width=14,state="disabled")
tnet.grid(row=5,column=1)

# bnet=tkinter.Button(window,text="Calculate Net Salary",width=15,command=net_salary)
# bnet.grid(row=5,column=2,columnspan=3)

lpass=tkinter.Label(window,text="Enter your password:")
lpass.grid(row=6,column=0,columnspan=2)
tpass=tkinter.Entry(window,width=30,show="*")
tpass.grid(row=6,column=2,columnspan=3)
password=tpass.get()

lrepass=tkinter.Label(window,text="Re-Enter your password:")
lrepass.grid(row=7,column=0,columnspan=2)
trepass=tkinter.Entry(window,width=30,show="*")
trepass.grid(row=7,column=2,columnspan=3)
repass=trepass.get()

confirm=tkinter.IntVar()
# checkbox=tkinter.Radiobutton(window,text=" I confirm the rules.",variable=confirm,value=1)
# checkbox.grid(row=8,column=0,columnspan=2)
def show_submit():
    if confirm.get()==1:
        bsubmit['state'] = tkinter.NORMAL
    else:
        bsubmit['state'] = tkinter.DISABLED
checkbox=tkinter.Checkbutton(window,text="I confirm the rules.",variable=confirm,offvalue=0,onvalue=1,command=show_submit)
checkbox.grid(row=8,column=0,columnspan=6)
bsubmit=tkinter.Button(window,text="Submit",width=40,state="disabled",command=submit)
bsubmit.grid(row=10,column=0,columnspan=8)



window.mainloop()
