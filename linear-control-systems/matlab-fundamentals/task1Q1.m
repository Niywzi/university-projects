clear;
clc;
row=4;
column=3;
for i=1:row
    for j=1:column
        m1(i,j)=input('Enter 12 numbers for the first matrix:');
    end
end
m1=reshape(m1,row,column);
disp(m1)

for i=1:row
    for j=1:column
        m2(i,j)=input('And 12 for the second please:');
    end
end
m2=reshape(m2,row,column);
disp(m2')

if m1(2,2)+m2(3,1)>15
    out1=m1*(m2');
    disp(out1)
elseif  m1(2,2)+m2(3,1)<15
    out2=min(m1(:))+min(m2(:));
    disp(out2)
else
    disp('idk bro try again')
end



