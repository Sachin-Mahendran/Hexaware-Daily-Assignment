import java.util.*;

class SortStatement {
    static class Transaction {
        String id,date; int amount,order;
        Transaction(String id,String date,int amount,int order){this.id=id;this.date=date;this.amount=amount;this.order=order;}
        public String toString(){return id+" "+date+" amount="+amount;}
    }
    static void insertion(Transaction[] a) {
        for(int i=1;i<a.length;i++){Transaction key=a[i];int j=i-1;
            while(j>=0 && a[j].date.compareTo(key.date)>0){a[j+1]=a[j];j--;} a[j+1]=key;}
    }
    static void mergeSort(Transaction[] a,int l,int r) {
        if(l>=r)return;int m=(l+r)/2;mergeSort(a,l,m);mergeSort(a,m+1,r);
        Transaction[] t=new Transaction[r-l+1];int i=l,j=m+1,k=0;
        while(i<=m&&j<=r)t[k++]=a[i].date.compareTo(a[j].date)<=0?a[i++]:a[j++];
        while(i<=m)t[k++]=a[i++];while(j<=r)t[k++]=a[j++];
        for(i=0;i<t.length;i++)a[l+i]=t[i];
    }
    public static void main(String[] args) {
        Transaction[] data={new Transaction("T1","2026-10-14 09:00",500,1),new Transaction("T2","2026-10-14 09:00",200,2),new Transaction("T3","2026-10-14 10:00",800,3)};
        Transaction[] a=data.clone(),b=data.clone();insertion(a);mergeSort(b,0,b.length-1);
        System.out.println("Insertion sort: "+Arrays.toString(a));
        System.out.println("Merge sort: "+Arrays.toString(b));
        System.out.println("Both sorts are stable here: T1 remains before T2 for the same timestamp.");
    }
}
