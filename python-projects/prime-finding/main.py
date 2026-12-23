import math

num1 = int(input("Enter First Number: "))
num2 = int(input("Enter Second Number: "))

# ERROR 1
primes_list=[]
for i in range(num1+1,num2):
    # ERROR 2
    divisor=2
    # ERROR 3
    is_prime=True
    while divisor<=math.isqrt(i) and is_prime==True:
        if i%divisor==0:
            is_prime=False
        divisor+=1
    if is_prime==True:
        primes_list.append(i)
print(primes_list)