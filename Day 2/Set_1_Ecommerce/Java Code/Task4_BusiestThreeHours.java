public class Task4_BusiestThreeHours {
    public static void main(String[] args) {
        int[] rpm={120,135,150,160,180,210,240,260,230,200,190,175,
                   160,155,170,185,220,250,280,300,270,230,180,140};
        int window=3, sum=0;
        for(int i=0;i<window;i++) sum+=rpm[i];
        int max=sum, start=0;
        for(int i=window;i<rpm.length;i++) {
            sum += rpm[i]-rpm[i-window];
            if(sum>max) { max=sum; start=i-window+1; }
        }
        System.out.println("Hourly requests: 24 values");
        System.out.println("Busiest 3-hour window: "+start+":00 to "+(start+3)+":00");
        System.out.println("Total requests in window: "+max);
        System.out.println("Average requests per minute: "+(max/3.0));
    }
}