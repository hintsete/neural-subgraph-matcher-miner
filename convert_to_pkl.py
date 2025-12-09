import networkx as nx
import pickle

# Create directed or undirected graph
graph = nx.DiGraph()  # or nx.Graph() if undirected

# Load edges from the text file
with open("data/roadnet-pennsylvania.txt", "r") as f:
    for line in f:
        if not line.startswith("#") and line.strip():
            a, b = line.strip().split("\t")
            graph.add_edge(int(a), int(b))

# Add required node attributes
for node in graph.nodes():
    graph.nodes[node]['label'] = 'road_intersection'
    graph.nodes[node]['id'] = str(node)

# Add required edge attributes
for u, v in graph.edges():
    graph.edges[u, v]['weight'] = 1.0
    graph.edges[u, v]['type'] = 'road_connection'

# Save as graph.pkl
with open("graph.pkl", "wb") as f:
    pickle.dump(graph, f)

print(f"Converted graph with {graph.number_of_nodes()} nodes and {graph.number_of_edges()} edges")
