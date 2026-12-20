import java.util.*;

class MinMaxDivideConquer {
    static int[] find(int[] a,int l,int r) {
        if(l==r)return new int[]{a[l],a[l]};
        if(r==l+1)return new int[]{Math.min(a[l],a[r]),Math.max(a[l],a[r])};
        int m=(l+r)/2;int[] x=find(a,l,m),y=find(a,m+1,r);
        return new int[]{Math.min(x[0],y[0]),Math.max(x[1],y[1])};
    }
    public static void main(String[] args) {
        int[] amounts={450,120,900,300,650,80,700};
        int[] result=find(amounts,0,amounts.length-1);
        int min=amounts[0],max=amounts[0];
        for(int x:amounts){if(x<min)min=x;if(x>max)max=x;}
        System.out.println("Divide-and-conquer minimum: "+result[0]+", maximum: "+result[1]);
        System.out.println("Brute-force minimum: "+min+", maximum: "+max);
    }
}
