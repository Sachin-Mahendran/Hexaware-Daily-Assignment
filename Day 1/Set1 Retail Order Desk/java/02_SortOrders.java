import java.util.*;

class SortOrders {
    static void bubbleSort(int[] a) {
        for (int i = 0; i < a.length - 1; i++) {
            for (int j = 0; j < a.length - 1 - i; j++)
                if (a[j] < a[j + 1]) { int t=a[j]; a[j]=a[j+1]; a[j+1]=t; }
            if (i < 3) System.out.println("Bubble pass " + (i+1) + ": " + Arrays.toString(a));
        }
    }
    static void mergeSort(int[] a, int l, int r) {
        if (l >= r) return;
        int m=(l+r)/2;
        mergeSort(a,l,m); mergeSort(a,m+1,r);
        int[] temp=new int[r-l+1]; int i=l,j=m+1,k=0;
        while(i<=m && j<=r) temp[k++]=a[i]>=a[j]?a[i++]:a[j++];
        while(i<=m) temp[k++]=a[i++];
        while(j<=r) temp[k++]=a[j++];
        for(i=0;i<temp.length;i++) a[l+i]=temp[i];
    }
    public static void main(String[] args) {
        int[] sample={450,120,800,300,650,200,900,500};
        int[] bubble=sample.clone(), merge=sample.clone(), built=sample.clone();
        System.out.println("First three bubble-sort passes:");
        bubbleSort(bubble);
        mergeSort(merge,0,merge.length-1);
        Arrays.sort(built);
        reverse(built);
        System.out.println("Merge sort descending: " + Arrays.toString(merge));
        System.out.println("Built-in sort descending: " + Arrays.toString(built));
        int n=10000; Random random=new Random(7); int[] data=new int[n];
        for(int i=0;i<n;i++) data[i]=random.nextInt(100000);
        int[] x=data.clone(), y=data.clone(), z=data.clone();
        long t=System.nanoTime(); bubbleSortQuiet(x); long bubbleTime=System.nanoTime()-t;
        t=System.nanoTime(); mergeSort(y,0,n-1); long mergeTime=System.nanoTime()-t;
        t=System.nanoTime(); Arrays.sort(z); long builtTime=System.nanoTime()-t;
        System.out.println("10,000 records time (ns) - Bubble: "+bubbleTime+", Merge: "+mergeTime+", Built-in: "+builtTime);
    }
    static void bubbleSortQuiet(int[] a) {
        for(int i=0;i<a.length-1;i++) for(int j=0;j<a.length-1-i;j++)
            if(a[j]<a[j+1]) {int t=a[j];a[j]=a[j+1];a[j+1]=t;}
    }
    static void reverse(int[] a) { for(int i=0,j=a.length-1;i<j;i++,j--){int t=a[i];a[i]=a[j];a[j]=t;} }
}
