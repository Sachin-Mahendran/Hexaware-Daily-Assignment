import java.util.*;
public class Task3_Microservice_Graph {
    static void bfs(Map<String,List<String>> g, String start) {
        Queue<String> q=new LinkedList<>(); Set<String> seen=new HashSet<>();
        q.add(start); seen.add(start); System.out.print("BFS: ");
        while(!q.isEmpty()) { String v=q.remove(); System.out.print(v+" ");
            for(String n:g.getOrDefault(v,new ArrayList<>())) if(seen.add(n)) q.add(n);
        } System.out.println();
    }
    static boolean cycle(Map<String,List<String>> g, String v, Set<String> visiting, Set<String> done) {
        if(visiting.contains(v)) return true;
        if(done.contains(v)) return false;
        visiting.add(v);
        for(String n:g.getOrDefault(v,new ArrayList<>())) if(cycle(g,n,visiting,done)) return true;
        visiting.remove(v); done.add(v); return false;
    }
    static void dfsOrder(Map<String,List<String>> g, String v, Set<String> seen, List<String> order) {
        if(!seen.add(v)) return;
        for(String n:g.getOrDefault(v,new ArrayList<>())) dfsOrder(g,n,seen,order);
        order.add(v);
    }
    public static void main(String[] args) {
        Map<String,List<String>> g=new LinkedHashMap<>();
        g.put("cart",Arrays.asList("pricing"));
        g.put("pricing",Arrays.asList("inventory"));
        g.put("inventory",Arrays.asList("payment"));
        g.put("payment",Arrays.asList("notification"));
        g.put("notification",new ArrayList<>());
        bfs(g,"cart");
        List<String> order=new ArrayList<>(); dfsOrder(g,"cart",new HashSet<>(),order);
        Collections.reverse(order);
        System.out.println("DFS deployment order: "+order);
        Set<String> visiting=new HashSet<>(), done=new HashSet<>();
        boolean hasCycle=false;
        for(String v:g.keySet()) if(cycle(g,v,visiting,done)) { hasCycle=true; break; }
        System.out.println("Cycle in normal dependencies: "+hasCycle);
        g.get("notification").add("cart"); // add a circular dependency for demonstration
        visiting.clear(); done.clear(); hasCycle=false;
        for(String v:g.keySet()) if(cycle(g,v,visiting,done)) { hasCycle=true; break; }
        System.out.println("Cycle after adding notification -> cart: "+hasCycle);
    }
}