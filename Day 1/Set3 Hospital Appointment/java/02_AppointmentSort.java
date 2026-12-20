import java.util.*;

class AppointmentSort {
    static class Appointment {
        int urgency,arrival;
        Appointment(int u,int a){urgency=u;arrival=a;}
        public String toString(){return "(urgency "+urgency+", arrival "+arrival+")";}
    }
    static boolean before(Appointment a,Appointment b){return a.urgency<b.urgency || (a.urgency==b.urgency&&a.arrival<b.arrival);}
    static int selection(Appointment[] a){int swaps=0;for(int i=0;i<a.length-1;i++){int min=i;for(int j=i+1;j<a.length;j++)if(before(a[j],a[min]))min=j;if(min!=i){Appointment t=a[i];a[i]=a[min];a[min]=t;swaps++;}}return swaps;}
    static int swaps=0;
    static int partition(Appointment[] a,int low,int high){Appointment pivot=a[high];int i=low-1;for(int j=low;j<high;j++)if(before(a[j],pivot)){i++;swap(a,i,j);}swap(a,i+1,high);return i+1;}
    static void swap(Appointment[] a,int i,int j){if(i!=j){Appointment t=a[i];a[i]=a[j];a[j]=t;swaps++;}}
    static void quick(Appointment[] a,int l,int r){if(l<r){int p=partition(a,l,r);quick(a,l,p-1);quick(a,p+1,r);}}
    public static void main(String[] args) {
        Appointment[] data={new Appointment(3,20),new Appointment(1,30),new Appointment(2,10),new Appointment(1,15),new Appointment(3,5)};
        Appointment[] a=data.clone(),b=data.clone();int selectionSwaps=selection(a);swaps=0;quick(b,0,b.length-1);int quickSwaps=swaps;
        System.out.println("Selection sort: "+Arrays.toString(a)+", swaps="+selectionSwaps);
        System.out.println("Quick sort: "+Arrays.toString(b)+", swaps="+quickSwaps);
        System.out.println("Lower urgency number is placed first; arrival time breaks ties.");
    }
}
