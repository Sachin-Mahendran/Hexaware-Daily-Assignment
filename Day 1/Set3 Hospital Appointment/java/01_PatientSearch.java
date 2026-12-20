class PatientSearch {
    static int linear(int[] a,int key){for(int i=0;i<a.length;i++)if(a[i]==key)return i;return -1;}
    static int binary(int[] a,int key){int l=0,r=a.length-1;while(l<=r){int m=(l+r)/2;if(a[m]==key)return m;if(a[m]<key)l=m+1;else r=m-1;}return -1;}
    public static void main(String[] args) {
        int[] patients=new int[20000];for(int i=0;i<patients.length;i++)patients[i]=50001+i;
        int[] keys=new int[1000];for(int i=0;i<keys.length;i++)keys[i]=patients[(i*17)%patients.length];
        long t=System.nanoTime();for(int key:keys)linear(patients,key);long linearTime=System.nanoTime()-t;
        t=System.nanoTime();for(int key:keys)binary(patients,key);long binaryTime=System.nanoTime()-t;
        System.out.println("Patient records: "+patients.length+", lookups: "+keys.length);
        System.out.println("Linear search total time: "+linearTime+" ns");
        System.out.println("Binary search total time: "+binaryTime+" ns");
    }
}
