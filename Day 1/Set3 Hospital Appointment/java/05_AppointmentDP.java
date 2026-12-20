import java.util.*;

class AppointmentDP {
    static class Slot {int start,end;Slot(int s,int e){start=s;end=e;}public String toString(){return start+"-"+end;}}
    static int greedy(Slot[] slots) {
        Slot[] a=slots.clone();Arrays.sort(a,Comparator.comparingInt(x->x.end));
        int count=0,lastEnd=-1;for(Slot s:a)if(s.start>=lastEnd){count++;lastEnd=s.end;}return count;
    }
    static int dynamic(Slot[] slots) {
        Slot[] a=slots.clone();Arrays.sort(a,Comparator.comparingInt(x->x.end));
        int n=a.length;int[] dp=new int[n+1];
        for(int i=1;i<=n;i++){int previous=0;for(int j=i-1;j>=1;j--)if(a[j-1].end<=a[i-1].start){previous=j;break;}
            dp[i]=Math.max(dp[i-1],1+dp[previous]);}
        return dp[n];
    }
    public static void main(String[] args) {
        Slot[] slots={new Slot(1,3),new Slot(2,5),new Slot(4,6),new Slot(6,8),new Slot(5,7)};
        System.out.println("Maximum appointments using greedy: "+greedy(slots));
        System.out.println("Maximum appointments using DP: "+dynamic(slots));
        System.out.println("Both give the maximum count for this unweighted interval-scheduling example.");
    }
}
