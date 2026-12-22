import java.util.*;
public class Task2_SKU_Hashing {
    static class Node { String key; Node next; Node(String k) { key=k; } }
    static class ChainedHashTable {
        Node[] table = new Node[10];
        int index(String key) { return Math.abs(key.hashCode() % table.length); }
        void put(String key) {
            int i=index(key); Node n=new Node(key); n.next=table[i]; table[i]=n;
        }
        boolean contains(String key) {
            for (Node n=table[index(key)]; n!=null; n=n.next)
                if (n.key.equals(key)) return true;
            return false;
        }
        void showBucket(String key) {
            int i=index(key); System.out.print("Bucket "+i+": ");
            for (Node n=table[i]; n!=null; n=n.next) System.out.print(n.key+" ");
            System.out.println();
        }
    }
    public static void main(String[] args) {
        ChainedHashTable custom=new ChainedHashTable();
        custom.put("SKU-101"); custom.put("SKU-111"); custom.put("SKU-121");
        System.out.println("Custom table lookup SKU-111: "+custom.contains("SKU-111"));
        // Find two strings that map to the same bucket to demonstrate chaining.
        String first=null, second=null;
        outer: for(int i=0;i<100;i++) {
            for(int j=i+1;j<100;j++) {
                String a="COL-"+i, b="COL-"+j;
                if(custom.index(a)==custom.index(b)) { first=a; second=b; break outer; }
            }
        }
        custom.put(first); custom.put(second);
        System.out.println("Collision demonstration (two keys share one bucket):");
        custom.showBucket(first);
        HashMap<String,Integer> map=new HashMap<>();
        long start=System.nanoTime();
        for(int i=0;i<100000;i++) map.put("SKU-"+i,i);
        long buildTime=System.nanoTime()-start;
        start=System.nanoTime();
        boolean found=true;
        for(int i=0;i<100000;i++) found &= map.containsKey("SKU-"+i);
        long lookupTime=System.nanoTime()-start;
        System.out.println("HashMap contains 100000 SKUs: "+found);
        System.out.println("HashMap build time (ms): "+(buildTime/1_000_000.0));
        System.out.println("HashMap lookup time for 100000 SKUs (ms): "+(lookupTime/1_000_000.0));
        System.out.println("Average expected lookup: O(1); timing depends on the computer.");
    }
}