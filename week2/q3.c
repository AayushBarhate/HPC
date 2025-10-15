#include <stdio.h>
#include <omp.h>

int main(){
int n;

printf("Enter number of elements : ");
scanf("%d",&n);

int arr[n];
printf("Enter %d elements : \n",n);
for(int i=0;i<n;i++){
    scanf("%d",&arr[i]);
}

int esum=0,odsum=0;
#pragma omp parallel sections 
   {
    #pragma omp section 
    {
 
        for(int i=0;i<n;i++)
            if(arr[i]%2==0) esum+=arr[i];
    }
    #pragma omp section
    {
        for(int i=0;i<n;i++)
            if(arr[i]%2!=0) odsum+=arr[i];
    }

  } 
printf("Sum of Even Numbers : %d\n",esum);
printf("Sum of Odd Numbers : %d",odsum);

return 0;
}