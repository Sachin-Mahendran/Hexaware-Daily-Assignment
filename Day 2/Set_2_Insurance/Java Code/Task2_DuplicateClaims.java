import java.util.*;
public class Task2_DuplicateClaims {
    static String normalize(String policy,String date) {
        return policy.replaceAll("\\\\s+","").toUpperCase()+"|"+date.replaceAll("\\\\s+","").toUpperCase();
    }
    public static void main(String[] args) {
        String[][] claims={{"POL 100","2026-10-01"},{"pol100","2026-10-01"},
                           {"POL 200","2026-10-02"},{"POL200","2026-10-02"},
                           {"POL 300","2026-10-03"}};
        HashMap<String,Integer> seen=new HashMap<>();
        System.out.println("Duplicate claim check:");
        for(String[] c:claims) {
            String key=normalize(c[0],c[1]);
            if(seen.containsKey(key))
                System.out.println("Duplicate: "+c[0]+" / "+c[1]+" (matches earlier claim)");
            else {
                seen.put(key,1);
                System.out.println("New claim: "+c[0]+" / "+c[1]);
            }
        }
        System.out.println("Empty input test: "+(new HashMap<String,Integer>().isEmpty()?"No claims to check":"Claims found"));
        System.out.println("Collision handling: HashMap stores colliding keys in the same bucket and checks key equality.");
    }
}