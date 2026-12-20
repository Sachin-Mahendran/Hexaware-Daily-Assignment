class BinarySearchTransactions {
    static int binary(int[] a,int key,int[] count) {
        int low=0,high=a.length-1;
        while(low<=high){count[0]++;int mid=(low+high)/2;
            if(a[mid]==key)return mid;
            if(a[mid]<key)low=mid+1;else high=mid-1;}
        return -1;
    }
    static int linear(int[] a,int key,int[] count) {
        for(int i=0;i<a.length;i++){count[0]++;if(a[i]==key)return i;} return -1;
    }
    public static void main(String[] args) {
        int[] ids=new int[100000]; for(int i=0;i<ids.length;i++)ids[i]=100001+i;
        int[] c={0}; binary(ids,150000,c); System.out.println("Binary best comparisons: "+c[0]);
        long total=0;
        for(int key:ids){c[0]=0;binary(ids,key,c);total+=c[0];}
        System.out.println("Binary average comparisons: "+(total/(double)ids.length));
        c[0]=0; binary(ids,999999,c); System.out.println("Binary worst (not found) comparisons: "+c[0]);
        c[0]=0; linear(ids,100001,c); System.out.println("Linear best comparisons: "+c[0]);
        total=0;
        for(int key:ids){c[0]=0;linear(ids,key,c);total+=c[0];}
        System.out.println("Linear average comparisons: "+(total/(double)ids.length));
        c[0]=0; linear(ids,999999,c); System.out.println("Linear worst (not found) comparisons: "+c[0]);
    }
}
