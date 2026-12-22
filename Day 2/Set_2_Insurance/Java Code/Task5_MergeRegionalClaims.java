import java.util.*;
public class Task5_MergeRegionalClaims {
    static int[] merge(int[] a,int[] b) {
        int[] result=new int[a.length+b.length]; int i=0,j=0,k=0;
        while(i<a.length && j<b.length) {
            if(a[i]<=b[j]) result[k++]=a[i++]; else result[k++]=b[j++];
        }
        while(i<a.length) result[k++]=a[i++];
        while(j<b.length) result[k++]=b[j++];
        return result;
    }
    public static void main(String[] args) {
        int[] north={101,104,108,115,120};
        int[] south={102,105,109,110,125};
        System.out.println("Merged claims: "+Arrays.toString(merge(north,south)));
        System.out.println("Empty input test: "+Arrays.toString(merge(new int[0],south)));
        System.out.println("Both empty test: "+Arrays.toString(merge(new int[0],new int[0])));
    }
}