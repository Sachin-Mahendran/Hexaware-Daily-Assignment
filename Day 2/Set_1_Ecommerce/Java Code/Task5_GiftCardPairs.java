public class Task5_GiftCardPairs {
    public static void main(String[] args) {
        int[] values={10,20,30,40,50,60,70,80,90};
        int target=100, left=0, right=values.length-1;
        System.out.println("Pairs for gift-card value "+target+":");
        boolean found=false;
        while(left<right) {
            int sum=values[left]+values[right];
            if(sum==target) {
                System.out.println(values[left]+" + "+values[right]+" = "+target);
                found=true; left++; right--;
            } else if(sum<target) left++;
            else right--;
        }
        if(!found) System.out.println("No pairs found.");
    }
}