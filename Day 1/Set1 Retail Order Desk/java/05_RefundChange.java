import java.util.*;

class RefundChange {
    static int greedy(int[] coins,int amount) {
        int count=0;
        for(int coin:coins) { count+=amount/coin; amount%=coin; }
        return amount==0?count:-1;
    }
    static int dynamic(int[] coins,int amount) {
        int[] dp=new int[amount+1]; Arrays.fill(dp,amount+1); dp[0]=0;
        for(int i=1;i<=amount;i++)
            for(int coin:coins) if(coin<=i) dp[i]=Math.min(dp[i],dp[i-coin]+1);
        return dp[amount]>amount?-1:dp[amount];
    }
    public static void main(String[] args) {
        int[] normal={10,5,2,1}; int amount=28;
        System.out.println("Greedy notes for 28: "+greedy(normal,amount));
        int[] special={4,3,1}; int test=6;
        System.out.println("Greedy coins for 6 with [4,3,1]: "+greedy(special,test));
        System.out.println("DP minimum coins for 6: "+dynamic(special,test));
    }
}
