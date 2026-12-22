public class Task4_ClaimSpikeWindow {
    public static void main(String[] args) {
        int[] claims={80,120,135,150,90,110,125,140,160,170,95,105,115,130};
        int longest=0,current=0,end=-1;
        for(int i=0;i<claims.length;i++) {
            if(claims[i]>100) current++; else current=0;
            if(current>longest){longest=current;end=i;}
        }
        System.out.println("Daily claims: 80 120 135 150 90 110 125 140 160 170 95 105 115 130");
        if(longest==0) System.out.println("No days exceeded 100 claims.");
        else System.out.println("Longest consecutive run above 100: "+longest+" days (day "+(end-longest+2)+" to day "+(end+1)+")");
    }
}