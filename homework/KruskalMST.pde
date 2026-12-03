// =====================================================
//  Minimum Spanning Tree - Kruskal's Algorithm (Processing)
//  SPACE : 한 단계 진행
//  A     : 자동 재생 on/off
//  R     : 새 그래프 생성
//  F     : 끝까지 한 번에 실행
// =====================================================
import java.util.Collections;

int N = 10;                 // 정점 수
float MAX_DIST = 260;       // 이 거리 이하인 정점 쌍만 간선으로 연결
int GRAPH_W = 700;          // 그래프 영역 너비 (오른쪽은 정보 패널)

PVector[] nodes;
ArrayList<Edge> edges = new ArrayList<Edge>();

// Union-Find
int[] parent, rnk;

int idx = 0;                // 다음에 검사할 간선 인덱스 (정렬된 순서)
int mstCount = 0;           // MST에 포함된 간선 수
float totalWeight = 0;
boolean autoPlay = false;
int lastStepTime = 0;
int interval = 600;         // 자동 재생 간격 (ms)

// ---------------- 간선 클래스 ----------------
class Edge implements Comparable<Edge> {
  int u, v;
  float w;
  int state = 0;            // 0: 미검사, 1: MST 채택, 2: 사이클이라 제외

  Edge(int u, int v, float w) {
    this.u = u; this.v = v; this.w = w;
  }

  int compareTo(Edge o) {
    return Float.compare(w, o.w);
  }
}

// ---------------- Union-Find ----------------
void initUF() {
  parent = new int[N];
  rnk = new int[N];
  for (int i = 0; i < N; i++) parent[i] = i;
}

int find(int x) {
  if (parent[x] != x) parent[x] = find(parent[x]);   // 경로 압축
  return parent[x];
}

boolean union(int a, int b) {
  int ra = find(a), rb = find(b);
  if (ra == rb) return false;                        // 같은 집합 → 사이클
  if (rnk[ra] < rnk[rb]) { int t = ra; ra = rb; rb = t; }
  parent[rb] = ra;                                   // 랭크 기준 합치기
  if (rnk[ra] == rnk[rb]) rnk[ra]++;
  return true;
}

// ---------------- 그래프 생성 ----------------
void generateGraph() {
  do {
    // 정점 배치 (서로 너무 가깝지 않게)
    nodes = new PVector[N];
    for (int i = 0; i < N; i++) {
      PVector p;
      boolean ok;
      do {
        p = new PVector(random(60, GRAPH_W - 60), random(80, height - 60));
        ok = true;
        for (int j = 0; j < i; j++) {
          if (PVector.dist(p, nodes[j]) < 90) { ok = false; break; }
        }
      } while (!ok);
      nodes[i] = p;
    }

    // 간선 생성 (가중치 = 거리 / 10, 정수)
    edges.clear();
    for (int i = 0; i < N; i++) {
      for (int j = i + 1; j < N; j++) {
        float d = PVector.dist(nodes[i], nodes[j]);
        if (d < MAX_DIST) edges.add(new Edge(i, j, round(d / 10)));
      }
    }
  } while (!isConnected());   // 연결 그래프가 될 때까지 다시 생성

  // 크루스칼 1단계: 간선을 가중치 오름차순 정렬
  Collections.sort(edges);

  initUF();
  idx = 0;
  mstCount = 0;
  totalWeight = 0;
  autoPlay = false;
}

boolean isConnected() {
  initUF();
  int comps = N;
  for (Edge e : edges) if (union(e.u, e.v)) comps--;
  return comps == 1;
}

// ---------------- 크루스칼 한 단계 ----------------
boolean finished() {
  return mstCount == N - 1 || idx >= edges.size();
}

void step() {
  if (finished()) return;
  Edge e = edges.get(idx);
  if (union(e.u, e.v)) {        // 서로 다른 집합 → MST에 추가
    e.state = 1;
    mstCount++;
    totalWeight += e.w;
  } else {                      // 같은 집합 → 사이클 발생, 버림
    e.state = 2;
  }
  idx++;
}

// ---------------- Processing 기본 함수 ----------------
void setup() {
  size(1000, 650);
  textFont(createFont("SansSerif", 14));
  generateGraph();
}

void draw() {
  background(250);

  if (autoPlay && !finished() && millis() - lastStepTime > interval) {
    step();
    lastStepTime = millis();
  }

  drawEdges();
  drawNodes();
  drawPanel();
}

void keyPressed() {
  if (key == ' ') step();
  else if (key == 'a' || key == 'A') { autoPlay = !autoPlay; lastStepTime = millis(); }
  else if (key == 'r' || key == 'R') generateGraph();
  else if (key == 'f' || key == 'F') while (!finished()) step();
}

// ---------------- 그리기 ----------------
void drawEdges() {
  Edge current = (idx > 0) ? edges.get(idx - 1) : null;

  for (Edge e : edges) {
    PVector a = nodes[e.u], b = nodes[e.v];

    if (e == current) {
      stroke(255, 150, 0); strokeWeight(6);            // 방금 검사한 간선
    } else if (e.state == 1) {
      stroke(40, 170, 80); strokeWeight(4);            // MST 간선
    } else if (e.state == 2) {
      stroke(220, 80, 80, 90); strokeWeight(1.5);      // 제외된 간선
    } else {
      stroke(190); strokeWeight(1.5);                  // 미검사
    }
    line(a.x, a.y, b.x, b.y);

    // 가중치 라벨
    float mx = (a.x + b.x) / 2, my = (a.y + b.y) / 2;
    noStroke();
    fill(255, 230);
    rectMode(CENTER);
    rect(mx, my, 24, 18, 4);
    fill(e.state == 2 ? color(200, 100, 100) : color(40));
    textAlign(CENTER, CENTER);
    textSize(12);
    text(int(e.w), mx, my);
  }
  rectMode(CORNER);
}

void drawNodes() {
  // 같은 집합(컴포넌트)의 정점은 같은 색으로 표시
  colorMode(HSB, 360, 100, 100);
  for (int i = 0; i < N; i++) {
    int root = find(i);
    fill(root * 360.0 / N, 55, 95);
    stroke(0, 0, 30);
    strokeWeight(2);
    ellipse(nodes[i].x, nodes[i].y, 34, 34);
    fill(0, 0, 10);
    textAlign(CENTER, CENTER);
    textSize(14);
    text(i, nodes[i].x, nodes[i].y);
  }
  colorMode(RGB, 255);
}

void drawPanel() {
  // 상단 제목
  fill(30);
  textAlign(LEFT, TOP);
  textSize(18);
  text("Kruskal's Algorithm - MST", 20, 15);
  textSize(13);
  fill(90);
  text("SPACE: 다음 단계   A: 자동 재생   F: 끝까지   R: 새 그래프", 20, 42);

  // 오른쪽 패널
  noStroke();
  fill(238);
  rect(GRAPH_W, 0, width - GRAPH_W, height);

  fill(30);
  textSize(15);
  text("정렬된 간선 목록", GRAPH_W + 20, 15);

  textSize(13);
  float y = 45;
  int maxRows = (height - 150) / 18;
  int start = max(0, min(idx - maxRows / 2, edges.size() - maxRows));  // 현재 위치가 보이게 스크롤
  for (int i = start; i < edges.size() && i < start + maxRows; i++) {
    Edge e = edges.get(i);
    String status;
    if (e.state == 1)      { fill(40, 150, 70);  status = "채택"; }
    else if (e.state == 2) { fill(200, 70, 70);  status = "사이클 → 제외"; }
    else                   { fill(120);          status = ""; }
    if (i == idx - 1) {    // 현재 간선 강조
      fill(255, 150, 0, 60);
      rect(GRAPH_W + 12, y - 2, width - GRAPH_W - 24, 18);
      fill(200, 110, 0);
    }
    text(nf(i + 1, 2) + ".  (" + e.u + " - " + e.v + ")  w=" + int(e.w) + "   " + status,
         GRAPH_W + 20, y);
    y += 18;
  }

  // 결과
  fill(30);
  textSize(14);
  float by = height - 95;
  text("MST 간선 수 : " + mstCount + " / " + (N - 1), GRAPH_W + 20, by);
  text("총 가중치    : " + int(totalWeight), GRAPH_W + 20, by + 22);
  if (finished()) {
    fill(40, 150, 70);
    text("완료! 최소 신장 트리 완성", GRAPH_W + 20, by + 48);
  } else if (autoPlay) {
    fill(255, 140, 0);
    text("자동 재생 중...", GRAPH_W + 20, by + 48);
  }
}
