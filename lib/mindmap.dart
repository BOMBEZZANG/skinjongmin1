import 'package:flutter/material.dart';
import 'dart:math' as math;

class MindMapApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mind Map',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MindMapScreen(),
    );
  }
}

class MindMapScreen extends StatefulWidget {
  @override
  _MindMapScreenState createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> with TickerProviderStateMixin {
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  late MindMapData _mindMapData;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _mindMapData = MindMapData();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleNode(String nodeId) {
    setState(() {
      _mindMapData.toggleNode(nodeId);
    });
    _animationController.forward(from: 0);
  }

  bool _isPointInNode(Offset point, MindMapNode node) {
    final nodeRect = Rect.fromCenter(
      center: node.position,
      width: node.width,
      height: node.height,
    );
    return nodeRect.contains(point);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('마인드맵'),
        backgroundColor: Colors.blue[600],
        actions: [
          IconButton(
            icon: Icon(Icons.zoom_in),
            onPressed: () {
              setState(() {
                _scale = (_scale * 1.2).clamp(0.05, 3.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.zoom_out),
            onPressed: () {
              setState(() {
                _scale = (_scale / 1.2).clamp(0.05, 3.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.center_focus_strong),
            onPressed: () {
              setState(() {
                _scale = 1.0;
                _offset = Offset.zero;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.unfold_more),
            onPressed: () {
              setState(() {
                _mindMapData.expandAll();
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.unfold_less),
            onPressed: () {
              setState(() {
                _mindMapData.collapseAll();
              });
            },
          ),
        ],
      ),
      body: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _offset += details.delta;
          });
        },
        onTapUp: (details) {
          final adjustedPosition = Offset(
            (details.localPosition.dx - _offset.dx) / _scale,
            (details.localPosition.dy - _offset.dy) / _scale,
          );
          
          for (final node in _mindMapData.getVisibleNodes()) {
            if (_isPointInNode(adjustedPosition, node)) {
              if (node.children.isNotEmpty && node.isExpandable) {
                _toggleNode(node.id);
              }
              break;
            }
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.grey[50],
          child: Transform(
            transform: Matrix4.identity()
              ..translate(_offset.dx, _offset.dy)
              ..scale(_scale),
            child: CustomPaint(
              painter: MindMapPainter(
                mindMapData: _mindMapData,
                onNodeTap: _toggleNode,
                animation: _animationController,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

class MindMapNode {
  final String id;
  final String text;
  final Color color;
  final Offset position;
  final List<MindMapNode> children;
  final double width;
  final double height;
  bool isExpanded;
  final bool isExpandable;

  MindMapNode({
    required this.id,
    required this.text,
    required this.color,
    required this.position,
    this.children = const [],
    this.width = 120,
    this.height = 40,
    this.isExpanded = true,
    this.isExpandable = true,
  });
}

class MindMapData {
  late Map<String, MindMapNode> _nodes;
  late MindMapNode _rootNode;

  MindMapData() {
    _initializeNodes();
  }

  Map<String, MindMapNode> get nodes => _nodes;
  MindMapNode get rootNode => _rootNode;

  void toggleNode(String nodeId) {
    if (_nodes.containsKey(nodeId) && _nodes[nodeId]!.isExpandable) {
      _nodes[nodeId]!.isExpanded = !_nodes[nodeId]!.isExpanded;
    }
  }

  void expandAll() {
    _nodes.values.forEach((node) {
      if (node.isExpandable) {
        node.isExpanded = true;
      }
    });
  }

  void collapseAll() {
    _nodes.values.forEach((node) {
      if (node.isExpandable && node.id != 'root') {
        node.isExpanded = false;
      }
    });
  }

  List<MindMapNode> getVisibleNodes() {
    List<MindMapNode> visibleNodes = [_rootNode];
    _addVisibleChildren(_rootNode, visibleNodes);
    return visibleNodes;
  }

  void _addVisibleChildren(MindMapNode parent, List<MindMapNode> visibleNodes) {
    if (parent.isExpanded) {
      for (final child in parent.children) {
        visibleNodes.add(child);
        _addVisibleChildren(child, visibleNodes);
      }
    }
  }

  void _initializeNodes() {
    _nodes = {};
    

    final unnamed_node_3804_4 = MindMapNode(
      id: 'unnamed_node_3804_4',
      text: '개념',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 302.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3804_4'] = unnamed_node_3804_4;

    final unnamed_node_4934_5 = MindMapNode(
      id: 'unnamed_node_4934_5',
      text: '영역',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 357.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4934_5'] = unnamed_node_4934_5;

    final unnamed_node_917_3 = MindMapNode(
      id: 'unnamed_node_917_3',
      text: '피부미용 정의',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 247.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3804_4, unnamed_node_4934_5],
      isExpandable: true,
    );
    _nodes['unnamed_node_917_3'] = unnamed_node_917_3;

    final unnamed_node_194_8 = MindMapNode(
      id: 'unnamed_node_194_8',
      text: '목적',
      color: Colors.blue[600]!,
      position: Offset(1050.0, 522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_194_8'] = unnamed_node_194_8;

    final unnamed_node_8780_9 = MindMapNode(
      id: 'unnamed_node_8780_9',
      text: '고객카드',
      color: Colors.blue[600]!,
      position: Offset(1050.0, 572.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8780_9'] = unnamed_node_8780_9;

    final unnamed_node_7348_7 = MindMapNode(
      id: 'unnamed_node_7348_7',
      text: '피부 상담',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 472.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_194_8, unnamed_node_8780_9],
      isExpandable: true,
    );
    _nodes['unnamed_node_7348_7'] = unnamed_node_7348_7;

    final unnamed_node_194_11 = MindMapNode(
      id: 'unnamed_node_194_11',
      text: '목적',
      color: Colors.brown[600]!,
      position: Offset(1050.0, 677.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_194_11'] = unnamed_node_194_11;

    final unnamed_node_7505_12 = MindMapNode(
      id: 'unnamed_node_7505_12',
      text: '제품',
      color: Colors.grey[600]!,
      position: Offset(1050.0, 727.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7505_12'] = unnamed_node_7505_12;

    final unnamed_node_4527_13 = MindMapNode(
      id: 'unnamed_node_4527_13',
      text: '순서',
      color: Colors.grey[600]!,
      position: Offset(1050.0, 777.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4527_13'] = unnamed_node_4527_13;

    final unnamed_node_2480_14 = MindMapNode(
      id: 'unnamed_node_2480_14',
      text: '주의사항',
      color: Colors.green[600]!,
      position: Offset(1050.0, 827.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2480_14'] = unnamed_node_2480_14;

    final unnamed_node_6175_10 = MindMapNode(
      id: 'unnamed_node_6175_10',
      text: '클렌징',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 627.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_194_11, unnamed_node_7505_12, unnamed_node_4527_13, unnamed_node_2480_14],
      isExpandable: true,
    );
    _nodes['unnamed_node_6175_10'] = unnamed_node_6175_10;

    final unnamed_node_8270_16 = MindMapNode(
      id: 'unnamed_node_8270_16',
      text: '효과',
      color: Colors.orange[600]!,
      position: Offset(1050.0, 932.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8270_16'] = unnamed_node_8270_16;

    final unnamed_node_4052_17 = MindMapNode(
      id: 'unnamed_node_4052_17',
      text: '종류',
      color: Colors.orange[600]!,
      position: Offset(1050.0, 982.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4052_17'] = unnamed_node_4052_17;

    final unnamed_node_6727_18 = MindMapNode(
      id: 'unnamed_node_6727_18',
      text: '적용 피부',
      color: Colors.purple[600]!,
      position: Offset(1050.0, 1032.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6727_18'] = unnamed_node_6727_18;

    final unnamed_node_8885_15 = MindMapNode(
      id: 'unnamed_node_8885_15',
      text: '딥클렌징',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 882.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8270_16, unnamed_node_4052_17, unnamed_node_6727_18],
      isExpandable: true,
    );
    _nodes['unnamed_node_8885_15'] = unnamed_node_8885_15;

    final unnamed_node_5779_20 = MindMapNode(
      id: 'unnamed_node_5779_20',
      text: '기본 동작',
      color: Colors.teal[600]!,
      position: Offset(1050.0, 1137.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5779_20'] = unnamed_node_5779_20;

    final unnamed_node_8270_21 = MindMapNode(
      id: 'unnamed_node_8270_21',
      text: '효과',
      color: Colors.teal[600]!,
      position: Offset(1050.0, 1187.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8270_21'] = unnamed_node_8270_21;

    final unnamed_node_2480_22 = MindMapNode(
      id: 'unnamed_node_2480_22',
      text: '주의사항',
      color: Colors.indigo[600]!,
      position: Offset(1050.0, 1237.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2480_22'] = unnamed_node_2480_22;

    final unnamed_node_8552_23 = MindMapNode(
      id: 'unnamed_node_8552_23',
      text: '닥터 자켓법',
      color: Colors.indigo[600]!,
      position: Offset(1050.0, 1287.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8552_23'] = unnamed_node_8552_23;

    final unnamed_node_7573_24 = MindMapNode(
      id: 'unnamed_node_7573_24',
      text: '림프 드레나쥐',
      color: Colors.amber[600]!,
      position: Offset(1050.0, 1337.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7573_24'] = unnamed_node_7573_24;

    final unnamed_node_7580_19 = MindMapNode(
      id: 'unnamed_node_7580_19',
      text: '매뉴얼 테크닉',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 1087.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5779_20, unnamed_node_8270_21, unnamed_node_2480_22, unnamed_node_8552_23, unnamed_node_7573_24],
      isExpandable: true,
    );
    _nodes['unnamed_node_7580_19'] = unnamed_node_7580_19;

    final unnamed_node_4052_26 = MindMapNode(
      id: 'unnamed_node_4052_26',
      text: '종류',
      color: Colors.cyan[600]!,
      position: Offset(1050.0, 1442.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4052_26'] = unnamed_node_4052_26;

    final unnamed_node_9049_27 = MindMapNode(
      id: 'unnamed_node_9049_27',
      text: '목적 효과',
      color: Colors.cyan[600]!,
      position: Offset(1050.0, 1492.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9049_27'] = unnamed_node_9049_27;

    final unnamed_node_8027_28 = MindMapNode(
      id: 'unnamed_node_8027_28',
      text: '사용법 주의사항',
      color: Colors.pink[600]!,
      position: Offset(1050.0, 1542.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8027_28'] = unnamed_node_8027_28;

    final unnamed_node_6662_29 = MindMapNode(
      id: 'unnamed_node_6662_29',
      text: '재료 성분',
      color: Colors.pink[600]!,
      position: Offset(1050.0, 1592.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6662_29'] = unnamed_node_6662_29;

    final unnamed_node_3805_25 = MindMapNode(
      id: 'unnamed_node_3805_25',
      text: '팩 마스크',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 1392.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4052_26, unnamed_node_9049_27, unnamed_node_8027_28, unnamed_node_6662_29],
      isExpandable: true,
    );
    _nodes['unnamed_node_3805_25'] = unnamed_node_3805_25;

    final unnamed_node_8037_31 = MindMapNode(
      id: 'unnamed_node_8037_31',
      text: '종류 방법',
      color: Colors.red[600]!,
      position: Offset(1050.0, 1697.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8037_31'] = unnamed_node_8037_31;

    final unnamed_node_6488_32 = MindMapNode(
      id: 'unnamed_node_6488_32',
      text: '왁스 제모',
      color: Colors.blue[600]!,
      position: Offset(1050.0, 1747.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6488_32'] = unnamed_node_6488_32;

    final unnamed_node_2480_33 = MindMapNode(
      id: 'unnamed_node_2480_33',
      text: '주의사항',
      color: Colors.blue[600]!,
      position: Offset(1050.0, 1797.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2480_33'] = unnamed_node_2480_33;

    final unnamed_node_8680_30 = MindMapNode(
      id: 'unnamed_node_8680_30',
      text: '제모',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 1647.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8037_31, unnamed_node_6488_32, unnamed_node_2480_33],
      isExpandable: true,
    );
    _nodes['unnamed_node_8680_30'] = unnamed_node_8680_30;

    final unnamed_node_7236_35 = MindMapNode(
      id: 'unnamed_node_7236_35',
      text: '효과 작용',
      color: Colors.brown[600]!,
      position: Offset(1050.0, 1902.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7236_35'] = unnamed_node_7236_35;

    final unnamed_node_7443_34 = MindMapNode(
      id: 'unnamed_node_7443_34',
      text: '습포',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 1852.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7236_35],
      isExpandable: true,
    );
    _nodes['unnamed_node_7443_34'] = unnamed_node_7443_34;

    final unnamed_node_9934_36 = MindMapNode(
      id: 'unnamed_node_9934_36',
      text: '마무리',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 1957.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9934_36'] = unnamed_node_9934_36;

    final unnamed_node_4638_38 = MindMapNode(
      id: 'unnamed_node_4638_38',
      text: '셀룰라이트',
      color: Colors.green[600]!,
      position: Offset(1050.0, 2062.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4638_38'] = unnamed_node_4638_38;

    final unnamed_node_2537_39 = MindMapNode(
      id: 'unnamed_node_2537_39',
      text: '수요법',
      color: Colors.green[600]!,
      position: Offset(1050.0, 2112.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2537_39'] = unnamed_node_2537_39;

    final unnamed_node_1758_37 = MindMapNode(
      id: 'unnamed_node_1758_37',
      text: '신체 부위 관리',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 2012.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4638_38, unnamed_node_2537_39],
      isExpandable: true,
    );
    _nodes['unnamed_node_1758_37'] = unnamed_node_1758_37;

    final unnamed_node_4651_6 = MindMapNode(
      id: 'unnamed_node_4651_6',
      text: '피부관리 과정',
      color: Colors.amber[400]!,
      position: Offset(700.0, 417.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7348_7, unnamed_node_6175_10, unnamed_node_8885_15, unnamed_node_7580_19, unnamed_node_3805_25, unnamed_node_8680_30, unnamed_node_7443_34, unnamed_node_9934_36, unnamed_node_1758_37],
      isExpandable: true,
    );
    _nodes['unnamed_node_4651_6'] = unnamed_node_4651_6;

    final unnamed_node_6253_2 = MindMapNode(
      id: 'unnamed_node_6253_2',
      text: '피부미용학',
      color: Colors.purple[300]!,
      position: Offset(400.0, 187.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_917_3, unnamed_node_4651_6],
      isExpandable: true,
    );
    _nodes['unnamed_node_6253_2'] = unnamed_node_6253_2;

    final unnamed_node_1695_43 = MindMapNode(
      id: 'unnamed_node_1695_43',
      text: '기저층',
      color: Colors.teal[600]!,
      position: Offset(1050.0, 2342.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1695_43'] = unnamed_node_1695_43;

    final unnamed_node_7506_44 = MindMapNode(
      id: 'unnamed_node_7506_44',
      text: '유극층',
      color: Colors.teal[600]!,
      position: Offset(1050.0, 2392.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7506_44'] = unnamed_node_7506_44;

    final unnamed_node_3000_45 = MindMapNode(
      id: 'unnamed_node_3000_45',
      text: '과립층',
      color: Colors.indigo[600]!,
      position: Offset(1050.0, 2442.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3000_45'] = unnamed_node_3000_45;

    final unnamed_node_3085_46 = MindMapNode(
      id: 'unnamed_node_3085_46',
      text: '투명층',
      color: Colors.indigo[600]!,
      position: Offset(1050.0, 2492.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3085_46'] = unnamed_node_3085_46;

    final unnamed_node_2496_47 = MindMapNode(
      id: 'unnamed_node_2496_47',
      text: '각질층',
      color: Colors.amber[600]!,
      position: Offset(1050.0, 2542.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2496_47'] = unnamed_node_2496_47;

    final unnamed_node_8705_48 = MindMapNode(
      id: 'unnamed_node_8705_48',
      text: '멜라닌 세포',
      color: Colors.amber[600]!,
      position: Offset(1050.0, 2592.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8705_48'] = unnamed_node_8705_48;

    final unnamed_node_2474_49 = MindMapNode(
      id: 'unnamed_node_2474_49',
      text: '각질 형성 세포',
      color: Colors.cyan[600]!,
      position: Offset(1050.0, 2642.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2474_49'] = unnamed_node_2474_49;

    final unnamed_node_3611_50 = MindMapNode(
      id: 'unnamed_node_3611_50',
      text: '랑게르한스 세포',
      color: Colors.cyan[600]!,
      position: Offset(1050.0, 2692.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3611_50'] = unnamed_node_3611_50;

    final unnamed_node_8376_51 = MindMapNode(
      id: 'unnamed_node_8376_51',
      text: '머켈 세포',
      color: Colors.pink[600]!,
      position: Offset(1050.0, 2742.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8376_51'] = unnamed_node_8376_51;

    final unnamed_node_5262_42 = MindMapNode(
      id: 'unnamed_node_5262_42',
      text: '표피',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 2292.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1695_43, unnamed_node_7506_44, unnamed_node_3000_45, unnamed_node_3085_46, unnamed_node_2496_47, unnamed_node_8705_48, unnamed_node_2474_49, unnamed_node_3611_50, unnamed_node_8376_51],
      isExpandable: true,
    );
    _nodes['unnamed_node_5262_42'] = unnamed_node_5262_42;

    final unnamed_node_3958_53 = MindMapNode(
      id: 'unnamed_node_3958_53',
      text: '구성 세포',
      color: Colors.red[600]!,
      position: Offset(1050.0, 2847.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3958_53'] = unnamed_node_3958_53;

    final unnamed_node_4918_54 = MindMapNode(
      id: 'unnamed_node_4918_54',
      text: '콜라겐',
      color: Colors.red[600]!,
      position: Offset(1050.0, 2897.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4918_54'] = unnamed_node_4918_54;

    final unnamed_node_2529_55 = MindMapNode(
      id: 'unnamed_node_2529_55',
      text: '엘라스틴',
      color: Colors.blue[600]!,
      position: Offset(1050.0, 2947.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2529_55'] = unnamed_node_2529_55;

    final unnamed_node_3213_52 = MindMapNode(
      id: 'unnamed_node_3213_52',
      text: '진피',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 2797.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3958_53, unnamed_node_4918_54, unnamed_node_2529_55],
      isExpandable: true,
    );
    _nodes['unnamed_node_3213_52'] = unnamed_node_3213_52;

    final unnamed_node_1140_56 = MindMapNode(
      id: 'unnamed_node_1140_56',
      text: '피하지방층',
      color: Colors.red[500]!,
      position: Offset(1050.0, 3002.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1140_56'] = unnamed_node_1140_56;

    final unnamed_node_9216_41 = MindMapNode(
      id: 'unnamed_node_9216_41',
      text: '피부 구조',
      color: Colors.green[400]!,
      position: Offset(700.0, 2237.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5262_42, unnamed_node_3213_52, unnamed_node_1140_56],
      isExpandable: true,
    );
    _nodes['unnamed_node_9216_41'] = unnamed_node_9216_41;

    final unnamed_node_2869_58 = MindMapNode(
      id: 'unnamed_node_2869_58',
      text: '체온 조절',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 3117.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2869_58'] = unnamed_node_2869_58;

    final unnamed_node_6882_59 = MindMapNode(
      id: 'unnamed_node_6882_59',
      text: '보호 작용',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 3172.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6882_59'] = unnamed_node_6882_59;

    final unnamed_node_9514_60 = MindMapNode(
      id: 'unnamed_node_9514_60',
      text: '감각 작용',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 3227.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9514_60'] = unnamed_node_9514_60;

    final unnamed_node_7777_61 = MindMapNode(
      id: 'unnamed_node_7777_61',
      text: '호흡 작용',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 3282.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7777_61'] = unnamed_node_7777_61;

    final unnamed_node_568_62 = MindMapNode(
      id: 'unnamed_node_568_62',
      text: '분비 작용',
      color: Colors.green[500]!,
      position: Offset(1050.0, 3337.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_568_62'] = unnamed_node_568_62;

    final unnamed_node_2948_57 = MindMapNode(
      id: 'unnamed_node_2948_57',
      text: '피부 기능',
      color: Colors.red[400]!,
      position: Offset(700.0, 3062.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2869_58, unnamed_node_6882_59, unnamed_node_9514_60, unnamed_node_7777_61, unnamed_node_568_62],
      isExpandable: true,
    );
    _nodes['unnamed_node_2948_57'] = unnamed_node_2948_57;

    final unnamed_node_8871_64 = MindMapNode(
      id: 'unnamed_node_8871_64',
      text: '건성 피부',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 3452.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8871_64'] = unnamed_node_8871_64;

    final unnamed_node_6948_65 = MindMapNode(
      id: 'unnamed_node_6948_65',
      text: '지성 피부',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 3507.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6948_65'] = unnamed_node_6948_65;

    final unnamed_node_5914_66 = MindMapNode(
      id: 'unnamed_node_5914_66',
      text: '민감성 피부',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 3562.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5914_66'] = unnamed_node_5914_66;

    final unnamed_node_7998_67 = MindMapNode(
      id: 'unnamed_node_7998_67',
      text: '복합성 피부',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 3617.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7998_67'] = unnamed_node_7998_67;

    final unnamed_node_2216_68 = MindMapNode(
      id: 'unnamed_node_2216_68',
      text: '모세혈관 확장 피부',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 3672.5),
      width: 105.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2216_68'] = unnamed_node_2216_68;

    final unnamed_node_6385_69 = MindMapNode(
      id: 'unnamed_node_6385_69',
      text: '노화 피부',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 3727.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6385_69'] = unnamed_node_6385_69;

    final unnamed_node_9994_70 = MindMapNode(
      id: 'unnamed_node_9994_70',
      text: '아토피성 피부',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 3782.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9994_70'] = unnamed_node_9994_70;

    final ph_71 = MindMapNode(
      id: 'ph_71',
      text: '피부 pH',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 3837.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['ph_71'] = ph_71;

    final unnamed_node_6925_72 = MindMapNode(
      id: 'unnamed_node_6925_72',
      text: '천연보습인자',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 3892.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6925_72'] = unnamed_node_6925_72;

    final unnamed_node_4083_63 = MindMapNode(
      id: 'unnamed_node_4083_63',
      text: '피부 유형 특징',
      color: Colors.grey[400]!,
      position: Offset(700.0, 3397.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8871_64, unnamed_node_6948_65, unnamed_node_5914_66, unnamed_node_7998_67, unnamed_node_2216_68, unnamed_node_6385_69, unnamed_node_9994_70, ph_71, unnamed_node_6925_72],
      isExpandable: true,
    );
    _nodes['unnamed_node_4083_63'] = unnamed_node_4083_63;

    final unnamed_node_4479_74 = MindMapNode(
      id: 'unnamed_node_4479_74',
      text: '여드름',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 4007.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4479_74'] = unnamed_node_4479_74;

    final unnamed_node_6523_75 = MindMapNode(
      id: 'unnamed_node_6523_75',
      text: '기미',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 4062.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6523_75'] = unnamed_node_6523_75;

    final unnamed_node_6489_76 = MindMapNode(
      id: 'unnamed_node_6489_76',
      text: '주름',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 4117.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6489_76'] = unnamed_node_6489_76;

    final unnamed_node_7844_77 = MindMapNode(
      id: 'unnamed_node_7844_77',
      text: '화상',
      color: Colors.red[500]!,
      position: Offset(1050.0, 4172.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7844_77'] = unnamed_node_7844_77;

    final unnamed_node_8350_78 = MindMapNode(
      id: 'unnamed_node_8350_78',
      text: '켈로이드',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 4227.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8350_78'] = unnamed_node_8350_78;

    final unnamed_node_9609_79 = MindMapNode(
      id: 'unnamed_node_9609_79',
      text: '한관종',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 4282.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9609_79'] = unnamed_node_9609_79;

    final unnamed_node_2130_80 = MindMapNode(
      id: 'unnamed_node_2130_80',
      text: '태선화',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 4337.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2130_80'] = unnamed_node_2130_80;

    final unnamed_node_632_81 = MindMapNode(
      id: 'unnamed_node_632_81',
      text: '티눈',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 4392.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_632_81'] = unnamed_node_632_81;

    final unnamed_node_5110_82 = MindMapNode(
      id: 'unnamed_node_5110_82',
      text: '무좀',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 4447.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5110_82'] = unnamed_node_5110_82;

    final unnamed_node_3497_83 = MindMapNode(
      id: 'unnamed_node_3497_83',
      text: '대상포진',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 4502.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3497_83'] = unnamed_node_3497_83;

    final unnamed_node_7601_73 = MindMapNode(
      id: 'unnamed_node_7601_73',
      text: '피부 질환 문제',
      color: Colors.amber[400]!,
      position: Offset(700.0, 3952.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4479_74, unnamed_node_6523_75, unnamed_node_6489_76, unnamed_node_7844_77, unnamed_node_8350_78, unnamed_node_9609_79, unnamed_node_2130_80, unnamed_node_632_81, unnamed_node_5110_82, unnamed_node_3497_83],
      isExpandable: true,
    );
    _nodes['unnamed_node_7601_73'] = unnamed_node_7601_73;

    final unnamed_node_7627_85 = MindMapNode(
      id: 'unnamed_node_7627_85',
      text: '피지선',
      color: Colors.green[500]!,
      position: Offset(1050.0, 4617.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7627_85'] = unnamed_node_7627_85;

    final unnamed_node_7949_86 = MindMapNode(
      id: 'unnamed_node_7949_86',
      text: '대한선',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 4672.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7949_86'] = unnamed_node_7949_86;

    final unnamed_node_7216_87 = MindMapNode(
      id: 'unnamed_node_7216_87',
      text: '소한선',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 4727.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7216_87'] = unnamed_node_7216_87;

    final unnamed_node_7603_84 = MindMapNode(
      id: 'unnamed_node_7603_84',
      text: '피지선 땀샘',
      color: Colors.grey[400]!,
      position: Offset(700.0, 4562.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7627_85, unnamed_node_7949_86, unnamed_node_7216_87],
      isExpandable: true,
    );
    _nodes['unnamed_node_7603_84'] = unnamed_node_7603_84;

    final unnamed_node_565_89 = MindMapNode(
      id: 'unnamed_node_565_89',
      text: '비타민 종류',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 4842.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_565_89'] = unnamed_node_565_89;

    final unnamed_node_3118_90 = MindMapNode(
      id: 'unnamed_node_3118_90',
      text: '탄수화물',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 4897.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3118_90'] = unnamed_node_3118_90;

    final unnamed_node_5173_91 = MindMapNode(
      id: 'unnamed_node_5173_91',
      text: '지질',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 4952.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5173_91'] = unnamed_node_5173_91;

    final unnamed_node_4525_92 = MindMapNode(
      id: 'unnamed_node_4525_92',
      text: '무기질',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 5007.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4525_92'] = unnamed_node_4525_92;

    final unnamed_node_8948_88 = MindMapNode(
      id: 'unnamed_node_8948_88',
      text: '영양소 비타민',
      color: Colors.orange[400]!,
      position: Offset(700.0, 4787.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_565_89, unnamed_node_3118_90, unnamed_node_5173_91, unnamed_node_4525_92],
      isExpandable: true,
    );
    _nodes['unnamed_node_8948_88'] = unnamed_node_8948_88;

    final unnamed_node_1037_94 = MindMapNode(
      id: 'unnamed_node_1037_94',
      text: '구성 요소',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 5122.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1037_94'] = unnamed_node_1037_94;

    final unnamed_node_4695_95 = MindMapNode(
      id: 'unnamed_node_4695_95',
      text: '세포 소기관',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 5177.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4695_95'] = unnamed_node_4695_95;

    final unnamed_node_2305_96 = MindMapNode(
      id: 'unnamed_node_2305_96',
      text: '세포막',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 5232.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2305_96'] = unnamed_node_2305_96;

    final unnamed_node_4607_93 = MindMapNode(
      id: 'unnamed_node_4607_93',
      text: '세포',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 5067.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1037_94, unnamed_node_4695_95, unnamed_node_2305_96],
      isExpandable: true,
    );
    _nodes['unnamed_node_4607_93'] = unnamed_node_4607_93;

    final unnamed_node_1891_98 = MindMapNode(
      id: 'unnamed_node_1891_98',
      text: '중추 신경계',
      color: Colors.red[500]!,
      position: Offset(1050.0, 5347.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1891_98'] = unnamed_node_1891_98;

    final unnamed_node_5222_99 = MindMapNode(
      id: 'unnamed_node_5222_99',
      text: '말초 신경계',
      color: Colors.red[500]!,
      position: Offset(1050.0, 5402.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5222_99'] = unnamed_node_5222_99;

    final unnamed_node_183_100 = MindMapNode(
      id: 'unnamed_node_183_100',
      text: '자율 신경',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 5457.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_183_100'] = unnamed_node_183_100;

    final unnamed_node_4184_101 = MindMapNode(
      id: 'unnamed_node_4184_101',
      text: '뇌신경',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 5512.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4184_101'] = unnamed_node_4184_101;

    final unnamed_node_7475_102 = MindMapNode(
      id: 'unnamed_node_7475_102',
      text: '척수신경',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 5567.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7475_102'] = unnamed_node_7475_102;

    final unnamed_node_8070_103 = MindMapNode(
      id: 'unnamed_node_8070_103',
      text: '뉴런',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 5622.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8070_103'] = unnamed_node_8070_103;

    final unnamed_node_2333_97 = MindMapNode(
      id: 'unnamed_node_2333_97',
      text: '신경계',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 5292.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1891_98, unnamed_node_5222_99, unnamed_node_183_100, unnamed_node_4184_101, unnamed_node_7475_102, unnamed_node_8070_103],
      isExpandable: true,
    );
    _nodes['unnamed_node_2333_97'] = unnamed_node_2333_97;

    final unnamed_node_9387_105 = MindMapNode(
      id: 'unnamed_node_9387_105',
      text: '골격계 기능',
      color: Colors.green[500]!,
      position: Offset(1050.0, 5737.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9387_105'] = unnamed_node_9387_105;

    final unnamed_node_831_106 = MindMapNode(
      id: 'unnamed_node_831_106',
      text: '뼈 종류',
      color: Colors.green[500]!,
      position: Offset(1050.0, 5792.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_831_106'] = unnamed_node_831_106;

    final unnamed_node_8897_107 = MindMapNode(
      id: 'unnamed_node_8897_107',
      text: '근육 종류',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 5847.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8897_107'] = unnamed_node_8897_107;

    final unnamed_node_8324_108 = MindMapNode(
      id: 'unnamed_node_8324_108',
      text: '근육 기능',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 5902.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8324_108'] = unnamed_node_8324_108;

    final unnamed_node_6021_104 = MindMapNode(
      id: 'unnamed_node_6021_104',
      text: '골격계 근육',
      color: Colors.brown[400]!,
      position: Offset(700.0, 5682.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9387_105, unnamed_node_831_106, unnamed_node_8897_107, unnamed_node_8324_108],
      isExpandable: true,
    );
    _nodes['unnamed_node_6021_104'] = unnamed_node_6021_104;

    final unnamed_node_2943_110 = MindMapNode(
      id: 'unnamed_node_2943_110',
      text: '혈액',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 6017.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2943_110'] = unnamed_node_2943_110;

    final unnamed_node_7288_111 = MindMapNode(
      id: 'unnamed_node_7288_111',
      text: '림프',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 6072.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7288_111'] = unnamed_node_7288_111;

    final unnamed_node_1888_112 = MindMapNode(
      id: 'unnamed_node_1888_112',
      text: '혈관',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 6127.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1888_112'] = unnamed_node_1888_112;

    final unnamed_node_9791_109 = MindMapNode(
      id: 'unnamed_node_9791_109',
      text: '순환계',
      color: Colors.orange[400]!,
      position: Offset(700.0, 5962.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2943_110, unnamed_node_7288_111, unnamed_node_1888_112],
      isExpandable: true,
    );
    _nodes['unnamed_node_9791_109'] = unnamed_node_9791_109;

    final unnamed_node_147_113 = MindMapNode(
      id: 'unnamed_node_147_113',
      text: '소화계',
      color: Colors.teal[400]!,
      position: Offset(700.0, 6187.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_147_113'] = unnamed_node_147_113;

    final unnamed_node_6075_114 = MindMapNode(
      id: 'unnamed_node_6075_114',
      text: '내분비계',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 6247.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6075_114'] = unnamed_node_6075_114;

    final unnamed_node_8844_115 = MindMapNode(
      id: 'unnamed_node_8844_115',
      text: '비뇨기계',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 6307.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8844_115'] = unnamed_node_8844_115;

    final unnamed_node_9682_116 = MindMapNode(
      id: 'unnamed_node_9682_116',
      text: '자외선',
      color: Colors.amber[400]!,
      position: Offset(700.0, 6367.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9682_116'] = unnamed_node_9682_116;

    final unnamed_node_8142_40 = MindMapNode(
      id: 'unnamed_node_8142_40',
      text: '피부학 및 해부생리학',
      color: Colors.brown[300]!,
      position: Offset(400.0, 2177.5),
      width: 114.0,
      height: 45.0,
      children: [unnamed_node_9216_41, unnamed_node_2948_57, unnamed_node_4083_63, unnamed_node_7601_73, unnamed_node_7603_84, unnamed_node_8948_88, unnamed_node_4607_93, unnamed_node_2333_97, unnamed_node_6021_104, unnamed_node_9791_109, unnamed_node_147_113, unnamed_node_6075_114, unnamed_node_8844_115, unnamed_node_9682_116],
      isExpandable: true,
    );
    _nodes['unnamed_node_8142_40'] = unnamed_node_8142_40;

    final unnamed_node_968_119 = MindMapNode(
      id: 'unnamed_node_968_119',
      text: '범위',
      color: Colors.red[500]!,
      position: Offset(1050.0, 6547.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_968_119'] = unnamed_node_968_119;

    final unnamed_node_987_120 = MindMapNode(
      id: 'unnamed_node_987_120',
      text: '의약품 비교',
      color: Colors.red[500]!,
      position: Offset(1050.0, 6602.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_987_120'] = unnamed_node_987_120;

    final unnamed_node_9108_118 = MindMapNode(
      id: 'unnamed_node_9108_118',
      text: '화장품 정의',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 6492.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_968_119, unnamed_node_987_120],
      isExpandable: true,
    );
    _nodes['unnamed_node_9108_118'] = unnamed_node_9108_118;

    final unnamed_node_8102_122 = MindMapNode(
      id: 'unnamed_node_8102_122',
      text: '안전성',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 6717.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8102_122'] = unnamed_node_8102_122;

    final unnamed_node_8391_123 = MindMapNode(
      id: 'unnamed_node_8391_123',
      text: '안정성',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 6772.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8391_123'] = unnamed_node_8391_123;

    final unnamed_node_6574_124 = MindMapNode(
      id: 'unnamed_node_6574_124',
      text: '사용성',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 6827.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6574_124'] = unnamed_node_6574_124;

    final unnamed_node_7023_125 = MindMapNode(
      id: 'unnamed_node_7023_125',
      text: '유효성',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 6882.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7023_125'] = unnamed_node_7023_125;

    final unnamed_node_6001_121 = MindMapNode(
      id: 'unnamed_node_6001_121',
      text: '화장품 품질 조건',
      color: Colors.red[400]!,
      position: Offset(700.0, 6662.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8102_122, unnamed_node_8391_123, unnamed_node_6574_124, unnamed_node_7023_125],
      isExpandable: true,
    );
    _nodes['unnamed_node_6001_121'] = unnamed_node_6001_121;

    final unnamed_node_6855_127 = MindMapNode(
      id: 'unnamed_node_6855_127',
      text: '기초 화장품',
      color: Colors.green[500]!,
      position: Offset(1050.0, 6997.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6855_127'] = unnamed_node_6855_127;

    final unnamed_node_238_128 = MindMapNode(
      id: 'unnamed_node_238_128',
      text: '메이크업 화장품',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 7052.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_238_128'] = unnamed_node_238_128;

    final unnamed_node_997_129 = MindMapNode(
      id: 'unnamed_node_997_129',
      text: '바디 화장품',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 7107.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_997_129'] = unnamed_node_997_129;

    final unnamed_node_9538_130 = MindMapNode(
      id: 'unnamed_node_9538_130',
      text: '모발용 화장품',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 7162.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9538_130'] = unnamed_node_9538_130;

    final unnamed_node_4863_132 = MindMapNode(
      id: 'unnamed_node_4863_132',
      text: '부향률',
      color: Colors.indigo[600]!,
      position: Offset(1050.0, 7267.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4863_132'] = unnamed_node_4863_132;

    final unnamed_node_122_133 = MindMapNode(
      id: 'unnamed_node_122_133',
      text: '노트',
      color: Colors.indigo[600]!,
      position: Offset(1050.0, 7317.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_122_133'] = unnamed_node_122_133;

    final unnamed_node_5077_134 = MindMapNode(
      id: 'unnamed_node_5077_134',
      text: '구비요건',
      color: Colors.amber[600]!,
      position: Offset(1050.0, 7367.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5077_134'] = unnamed_node_5077_134;

    final unnamed_node_815_135 = MindMapNode(
      id: 'unnamed_node_815_135',
      text: '추출 방법',
      color: Colors.amber[600]!,
      position: Offset(1050.0, 7417.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_815_135'] = unnamed_node_815_135;

    final unnamed_node_8766_131 = MindMapNode(
      id: 'unnamed_node_8766_131',
      text: '방향 화장품',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 7217.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4863_132, unnamed_node_122_133, unnamed_node_5077_134, unnamed_node_815_135],
      isExpandable: true,
    );
    _nodes['unnamed_node_8766_131'] = unnamed_node_8766_131;

    final unnamed_node_7721_126 = MindMapNode(
      id: 'unnamed_node_7721_126',
      text: '화장품 종류 분류',
      color: Colors.grey[400]!,
      position: Offset(700.0, 6942.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6855_127, unnamed_node_238_128, unnamed_node_997_129, unnamed_node_9538_130, unnamed_node_8766_131],
      isExpandable: true,
    );
    _nodes['unnamed_node_7721_126'] = unnamed_node_7721_126;

    final unnamed_node_9435_137 = MindMapNode(
      id: 'unnamed_node_9435_137',
      text: '보습제',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 7532.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9435_137'] = unnamed_node_9435_137;

    final unnamed_node_5332_138 = MindMapNode(
      id: 'unnamed_node_5332_138',
      text: '미백 성분',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 7587.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5332_138'] = unnamed_node_5332_138;

    final unnamed_node_6943_139 = MindMapNode(
      id: 'unnamed_node_6943_139',
      text: '여드름 관리 성분',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 7642.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6943_139'] = unnamed_node_6943_139;

    final unnamed_node_8032_140 = MindMapNode(
      id: 'unnamed_node_8032_140',
      text: '계면활성제',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 7697.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8032_140'] = unnamed_node_8032_140;

    final unnamed_node_6293_141 = MindMapNode(
      id: 'unnamed_node_6293_141',
      text: '캐리어 오일',
      color: Colors.red[500]!,
      position: Offset(1050.0, 7752.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6293_141'] = unnamed_node_6293_141;

    final unnamed_node_9797_142 = MindMapNode(
      id: 'unnamed_node_9797_142',
      text: '방부제',
      color: Colors.red[500]!,
      position: Offset(1050.0, 7807.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9797_142'] = unnamed_node_9797_142;

    final unnamed_node_764_143 = MindMapNode(
      id: 'unnamed_node_764_143',
      text: '색소',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 7862.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_764_143'] = unnamed_node_764_143;

    final aha_144 = MindMapNode(
      id: 'aha_144',
      text: 'AHA',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 7917.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['aha_144'] = aha_144;

    final unnamed_node_1790_136 = MindMapNode(
      id: 'unnamed_node_1790_136',
      text: '화장품 성분 원료',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 7477.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9435_137, unnamed_node_5332_138, unnamed_node_6943_139, unnamed_node_8032_140, unnamed_node_6293_141, unnamed_node_9797_142, unnamed_node_764_143, aha_144],
      isExpandable: true,
    );
    _nodes['unnamed_node_1790_136'] = unnamed_node_1790_136;

    final unnamed_node_6194_146 = MindMapNode(
      id: 'unnamed_node_6194_146',
      text: '기술',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 8032.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6194_146'] = unnamed_node_6194_146;

    final unnamed_node_2991_147 = MindMapNode(
      id: 'unnamed_node_2991_147',
      text: '유화 형태',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 8087.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2991_147'] = unnamed_node_2991_147;

    final unnamed_node_6471_145 = MindMapNode(
      id: 'unnamed_node_6471_145',
      text: '화장품 제조',
      color: Colors.blue[400]!,
      position: Offset(700.0, 7977.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6194_146, unnamed_node_2991_147],
      isExpandable: true,
    );
    _nodes['unnamed_node_6471_145'] = unnamed_node_6471_145;

    final unnamed_node_5882_149 = MindMapNode(
      id: 'unnamed_node_5882_149',
      text: '에센셜 오일',
      color: Colors.green[500]!,
      position: Offset(1050.0, 8202.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5882_149'] = unnamed_node_5882_149;

    final unnamed_node_7461_150 = MindMapNode(
      id: 'unnamed_node_7461_150',
      text: '사용법',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 8257.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7461_150'] = unnamed_node_7461_150;

    final unnamed_node_8223_148 = MindMapNode(
      id: 'unnamed_node_8223_148',
      text: '아로마테라피',
      color: Colors.grey[400]!,
      position: Offset(700.0, 8147.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5882_149, unnamed_node_7461_150],
      isExpandable: true,
    );
    _nodes['unnamed_node_8223_148'] = unnamed_node_8223_148;

    final unnamed_node_9351_117 = MindMapNode(
      id: 'unnamed_node_9351_117',
      text: '화장품학',
      color: Colors.amber[300]!,
      position: Offset(400.0, 6432.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9108_118, unnamed_node_6001_121, unnamed_node_7721_126, unnamed_node_1790_136, unnamed_node_6471_145, unnamed_node_8223_148],
      isExpandable: true,
    );
    _nodes['unnamed_node_9351_117'] = unnamed_node_9351_117;

    final unnamed_node_2839_153 = MindMapNode(
      id: 'unnamed_node_2839_153',
      text: '우드램프',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 8437.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2839_153'] = unnamed_node_2839_153;

    final unnamed_node_8832_154 = MindMapNode(
      id: 'unnamed_node_8832_154',
      text: '확대경',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 8492.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8832_154'] = unnamed_node_8832_154;

    final unnamed_node_2814_155 = MindMapNode(
      id: 'unnamed_node_2814_155',
      text: '수분 측정기',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 8547.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2814_155'] = unnamed_node_2814_155;

    final unnamed_node_3299_156 = MindMapNode(
      id: 'unnamed_node_3299_156',
      text: '스킨스코프',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 8602.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3299_156'] = unnamed_node_3299_156;

    final ph_157 = MindMapNode(
      id: 'ph_157',
      text: 'pH 측정기',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 8657.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['ph_157'] = ph_157;

    final unnamed_node_9169_152 = MindMapNode(
      id: 'unnamed_node_9169_152',
      text: '피부 분석 기기',
      color: Colors.orange[400]!,
      position: Offset(700.0, 8382.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2839_153, unnamed_node_8832_154, unnamed_node_2814_155, unnamed_node_3299_156, ph_157],
      isExpandable: true,
    );
    _nodes['unnamed_node_9169_152'] = unnamed_node_9169_152;

    final unnamed_node_1028_159 = MindMapNode(
      id: 'unnamed_node_1028_159',
      text: '스티머',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 8772.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1028_159'] = unnamed_node_1028_159;

    final unnamed_node_1100_160 = MindMapNode(
      id: 'unnamed_node_1100_160',
      text: '진공 흡입기',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 8827.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1100_160'] = unnamed_node_1100_160;

    final unnamed_node_318_161 = MindMapNode(
      id: 'unnamed_node_318_161',
      text: '적외선등',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 8882.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_318_161'] = unnamed_node_318_161;

    final unnamed_node_5774_162 = MindMapNode(
      id: 'unnamed_node_5774_162',
      text: '브러싱',
      color: Colors.red[500]!,
      position: Offset(1050.0, 8937.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5774_162'] = unnamed_node_5774_162;

    final unnamed_node_9828_163 = MindMapNode(
      id: 'unnamed_node_9828_163',
      text: '갈바닉 전류',
      color: Colors.red[500]!,
      position: Offset(1050.0, 8992.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9828_163'] = unnamed_node_9828_163;

    final unnamed_node_3987_164 = MindMapNode(
      id: 'unnamed_node_3987_164',
      text: '고주파기',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 9047.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3987_164'] = unnamed_node_3987_164;

    final unnamed_node_8409_165 = MindMapNode(
      id: 'unnamed_node_8409_165',
      text: '파라핀 왁스기',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 9102.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8409_165'] = unnamed_node_8409_165;

    final unnamed_node_8312_166 = MindMapNode(
      id: 'unnamed_node_8312_166',
      text: '바이브레이터',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 9157.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8312_166'] = unnamed_node_8312_166;

    final unnamed_node_6691_167 = MindMapNode(
      id: 'unnamed_node_6691_167',
      text: '엔더몰로지',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 9212.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6691_167'] = unnamed_node_6691_167;

    final unnamed_node_6251_168 = MindMapNode(
      id: 'unnamed_node_6251_168',
      text: '스킨 스크러버',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 9267.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6251_168'] = unnamed_node_6251_168;

    final unnamed_node_2660_169 = MindMapNode(
      id: 'unnamed_node_2660_169',
      text: '이온토포레시스',
      color: Colors.green[500]!,
      position: Offset(1050.0, 9322.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2660_169'] = unnamed_node_2660_169;

    final unnamed_node_133_158 = MindMapNode(
      id: 'unnamed_node_133_158',
      text: '피부 관리 기기',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 8717.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1028_159, unnamed_node_1100_160, unnamed_node_318_161, unnamed_node_5774_162, unnamed_node_9828_163, unnamed_node_3987_164, unnamed_node_8409_165, unnamed_node_8312_166, unnamed_node_6691_167, unnamed_node_6251_168, unnamed_node_2660_169],
      isExpandable: true,
    );
    _nodes['unnamed_node_133_158'] = unnamed_node_133_158;

    final unnamed_node_5699_171 = MindMapNode(
      id: 'unnamed_node_5699_171',
      text: '전류',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 9437.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5699_171'] = unnamed_node_5699_171;

    final unnamed_node_6499_172 = MindMapNode(
      id: 'unnamed_node_6499_172',
      text: '이온',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 9492.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6499_172'] = unnamed_node_6499_172;

    final unnamed_node_1952_173 = MindMapNode(
      id: 'unnamed_node_1952_173',
      text: '전해질',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 9547.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1952_173'] = unnamed_node_1952_173;

    final unnamed_node_4767_174 = MindMapNode(
      id: 'unnamed_node_4767_174',
      text: '퓨즈',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 9602.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4767_174'] = unnamed_node_4767_174;

    final unnamed_node_3980_170 = MindMapNode(
      id: 'unnamed_node_3980_170',
      text: '전기 관련',
      color: Colors.grey[400]!,
      position: Offset(700.0, 9382.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5699_171, unnamed_node_6499_172, unnamed_node_1952_173, unnamed_node_4767_174],
      isExpandable: true,
    );
    _nodes['unnamed_node_3980_170'] = unnamed_node_3980_170;

    final unnamed_node_9498_176 = MindMapNode(
      id: 'unnamed_node_9498_176',
      text: '일반적 주의',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 9717.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9498_176'] = unnamed_node_9498_176;

    final unnamed_node_1133_177 = MindMapNode(
      id: 'unnamed_node_1133_177',
      text: '부적용 대상',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 9772.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1133_177'] = unnamed_node_1133_177;

    final unnamed_node_436_175 = MindMapNode(
      id: 'unnamed_node_436_175',
      text: '기기 사용 주의사항',
      color: Colors.purple[400]!,
      position: Offset(700.0, 9662.5),
      width: 105.0,
      height: 45.0,
      children: [unnamed_node_9498_176, unnamed_node_1133_177],
      isExpandable: true,
    );
    _nodes['unnamed_node_436_175'] = unnamed_node_436_175;

    final unnamed_node_9802_151 = MindMapNode(
      id: 'unnamed_node_9802_151',
      text: '피부미용기기학',
      color: Colors.green[300]!,
      position: Offset(400.0, 8322.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9169_152, unnamed_node_133_158, unnamed_node_3980_170, unnamed_node_436_175],
      isExpandable: true,
    );
    _nodes['unnamed_node_9802_151'] = unnamed_node_9802_151;

    final unnamed_node_4672_180 = MindMapNode(
      id: 'unnamed_node_4672_180',
      text: '공중보건학',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 9952.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4672_180'] = unnamed_node_4672_180;

    final unnamed_node_2546_181 = MindMapNode(
      id: 'unnamed_node_2546_181',
      text: '보건행정',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 10007.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2546_181'] = unnamed_node_2546_181;

    final unnamed_node_2847_182 = MindMapNode(
      id: 'unnamed_node_2847_182',
      text: '보건 수준 평가',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 10062.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2847_182'] = unnamed_node_2847_182;

    final unnamed_node_8041_179 = MindMapNode(
      id: 'unnamed_node_8041_179',
      text: '보건 위생 개념',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 9897.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4672_180, unnamed_node_2546_181, unnamed_node_2847_182],
      isExpandable: true,
    );
    _nodes['unnamed_node_8041_179'] = unnamed_node_8041_179;

    final unnamed_node_3924_184 = MindMapNode(
      id: 'unnamed_node_3924_184',
      text: '종류 분류',
      color: Colors.red[500]!,
      position: Offset(1050.0, 10177.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3924_184'] = unnamed_node_3924_184;

    final unnamed_node_4354_185 = MindMapNode(
      id: 'unnamed_node_4354_185',
      text: '원인 전파',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 10232.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4354_185'] = unnamed_node_4354_185;

    final unnamed_node_5734_186 = MindMapNode(
      id: 'unnamed_node_5734_186',
      text: '관리 예방',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 10287.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5734_186'] = unnamed_node_5734_186;

    final unnamed_node_6690_183 = MindMapNode(
      id: 'unnamed_node_6690_183',
      text: '전염병 감염병',
      color: Colors.pink[400]!,
      position: Offset(700.0, 10122.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3924_184, unnamed_node_4354_185, unnamed_node_5734_186],
      isExpandable: true,
    );
    _nodes['unnamed_node_6690_183'] = unnamed_node_6690_183;

    final unnamed_node_6728_188 = MindMapNode(
      id: 'unnamed_node_6728_188',
      text: '종류 원인균',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 10402.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6728_188'] = unnamed_node_6728_188;

    final unnamed_node_7177_187 = MindMapNode(
      id: 'unnamed_node_7177_187',
      text: '식중독',
      color: Colors.blue[400]!,
      position: Offset(700.0, 10347.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6728_188],
      isExpandable: true,
    );
    _nodes['unnamed_node_7177_187'] = unnamed_node_7177_187;

    final unnamed_node_7479_190 = MindMapNode(
      id: 'unnamed_node_7479_190',
      text: '정의',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 10517.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7479_190'] = unnamed_node_7479_190;

    final unnamed_node_2500_191 = MindMapNode(
      id: 'unnamed_node_2500_191',
      text: '방법',
      color: Colors.green[500]!,
      position: Offset(1050.0, 10572.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2500_191'] = unnamed_node_2500_191;

    final unnamed_node_2733_192 = MindMapNode(
      id: 'unnamed_node_2733_192',
      text: '약품 성분',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 10627.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2733_192'] = unnamed_node_2733_192;

    final unnamed_node_2480_193 = MindMapNode(
      id: 'unnamed_node_2480_193',
      text: '주의사항',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 10682.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2480_193'] = unnamed_node_2480_193;

    final unnamed_node_9512_189 = MindMapNode(
      id: 'unnamed_node_9512_189',
      text: '소독 멸균',
      color: Colors.brown[400]!,
      position: Offset(700.0, 10462.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7479_190, unnamed_node_2500_191, unnamed_node_2733_192, unnamed_node_2480_193],
      isExpandable: true,
    );
    _nodes['unnamed_node_9512_189'] = unnamed_node_9512_189;

    final unnamed_node_1477_195 = MindMapNode(
      id: 'unnamed_node_1477_195',
      text: '조명 기준',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 10797.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1477_195'] = unnamed_node_1477_195;

    final unnamed_node_4258_196 = MindMapNode(
      id: 'unnamed_node_4258_196',
      text: '온도 습도',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 10852.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4258_196'] = unnamed_node_4258_196;

    final unnamed_node_9522_197 = MindMapNode(
      id: 'unnamed_node_9522_197',
      text: '공기 오염',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 10907.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9522_197'] = unnamed_node_9522_197;

    final unnamed_node_7235_194 = MindMapNode(
      id: 'unnamed_node_7235_194',
      text: '환경 위생',
      color: Colors.orange[400]!,
      position: Offset(700.0, 10742.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1477_195, unnamed_node_4258_196, unnamed_node_9522_197],
      isExpandable: true,
    );
    _nodes['unnamed_node_7235_194'] = unnamed_node_7235_194;

    final unnamed_node_5198_199 = MindMapNode(
      id: 'unnamed_node_5198_199',
      text: '면허 관련',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 11022.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5198_199'] = unnamed_node_5198_199;

    final unnamed_node_5357_200 = MindMapNode(
      id: 'unnamed_node_5357_200',
      text: '영업 관련',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 11077.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5357_200'] = unnamed_node_5357_200;

    final unnamed_node_4381_201 = MindMapNode(
      id: 'unnamed_node_4381_201',
      text: '위생 교육',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 11132.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4381_201'] = unnamed_node_4381_201;

    final unnamed_node_180_202 = MindMapNode(
      id: 'unnamed_node_180_202',
      text: '위생 감시 평가',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 11187.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_180_202'] = unnamed_node_180_202;

    final unnamed_node_9302_203 = MindMapNode(
      id: 'unnamed_node_9302_203',
      text: '과징금 과태료',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 11242.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9302_203'] = unnamed_node_9302_203;

    final unnamed_node_1391_204 = MindMapNode(
      id: 'unnamed_node_1391_204',
      text: '벌칙',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 11297.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1391_204'] = unnamed_node_1391_204;

    final unnamed_node_354_205 = MindMapNode(
      id: 'unnamed_node_354_205',
      text: '청문',
      color: Colors.red[500]!,
      position: Offset(1050.0, 11352.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_354_205'] = unnamed_node_354_205;

    final unnamed_node_2481_198 = MindMapNode(
      id: 'unnamed_node_2481_198',
      text: '법규 행정처분',
      color: Colors.teal[400]!,
      position: Offset(700.0, 10967.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5198_199, unnamed_node_5357_200, unnamed_node_4381_201, unnamed_node_180_202, unnamed_node_9302_203, unnamed_node_1391_204, unnamed_node_354_205],
      isExpandable: true,
    );
    _nodes['unnamed_node_2481_198'] = unnamed_node_2481_198;

    final unnamed_node_5378_178 = MindMapNode(
      id: 'unnamed_node_5378_178',
      text: '공중위생학',
      color: Colors.teal[300]!,
      position: Offset(400.0, 9837.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8041_179, unnamed_node_6690_183, unnamed_node_7177_187, unnamed_node_9512_189, unnamed_node_7235_194, unnamed_node_2481_198],
      isExpandable: true,
    );
    _nodes['unnamed_node_5378_178'] = unnamed_node_5378_178;

    final unnamed_node_1857_1 = MindMapNode(
      id: 'unnamed_node_1857_1',
      text: '미용사(피부)',
      color: Colors.orange[200]!,
      position: Offset(150.0, 122.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6253_2, unnamed_node_8142_40, unnamed_node_9351_117, unnamed_node_9802_151, unnamed_node_5378_178],
      isExpandable: true,
    );
    _nodes['unnamed_node_1857_1'] = unnamed_node_1857_1;
    _rootNode = _nodes['unnamed_node_1857_1']!;
  }
}

class MindMapPainter extends CustomPainter {
  final MindMapData mindMapData;
  final Function(String) onNodeTap;
  final Animation<double> animation;

  MindMapPainter({
    required this.mindMapData,
    required this.onNodeTap,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final visibleNodes = mindMapData.getVisibleNodes();

    // 연결선 그리기
    _drawConnections(canvas, paint, visibleNodes);
    
    // 노드 그리기
    _drawNodes(canvas, textPainter, visibleNodes, size);
  }

  void _drawConnections(Canvas canvas, Paint paint, List<MindMapNode> visibleNodes) {
    paint.color = Colors.grey[400]!;
    paint.strokeWidth = 2.0;

    for (final node in visibleNodes) {
      if (node.isExpanded) {
        for (final child in node.children) {
          if (visibleNodes.contains(child)) {
            _drawCurvedLine(canvas, paint, node.position, child.position);
          }
        }
      }
    }
  }

  void _drawCurvedLine(Canvas canvas, Paint paint, Offset start, Offset end) {
    final path = Path();
    path.moveTo(start.dx, start.dy);
    
    final controlPoint1 = Offset(
      start.dx + (end.dx - start.dx) * 0.5,
      start.dy,
    );
    final controlPoint2 = Offset(
      start.dx + (end.dx - start.dx) * 0.5,
      end.dy,
    );
    
    path.cubicTo(
      controlPoint1.dx, controlPoint1.dy,
      controlPoint2.dx, controlPoint2.dy,
      end.dx, end.dy,
    );
    
    canvas.drawPath(path, paint);
  }

  void _drawNodes(Canvas canvas, TextPainter textPainter, List<MindMapNode> visibleNodes, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final node in visibleNodes) {
      _drawNode(canvas, textPainter, paint, node, size);
    }
  }

  void _drawNode(Canvas canvas, TextPainter textPainter, Paint paint, MindMapNode node, Size size) {
    // 노드 배경 그리기
    paint.color = node.color;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: node.position, width: node.width, height: node.height),
      Radius.circular(20),
    );
    canvas.drawRRect(rect, paint);

    // 테두리 그리기
    paint.style = PaintingStyle.stroke;
    paint.color = node.color.withOpacity(0.8);
    paint.strokeWidth = 2;
    canvas.drawRRect(rect, paint);
    paint.style = PaintingStyle.fill;

    // 확장/축소 아이콘 그리기 (하위 노드가 있는 경우)
    if (node.children.isNotEmpty && node.isExpandable) {
      _drawExpandIcon(canvas, paint, node);
    }

    // 텍스트 그리기
    textPainter.text = TextSpan(
      text: node.text,
      style: TextStyle(
        color: Colors.black87,
        fontSize: node.text.length > 8 ? 11 : 12,
        fontWeight: FontWeight.w600,
      ),
    );
    textPainter.layout(maxWidth: node.width - 10);
    
    final textOffset = Offset(
      node.position.dx - textPainter.width / 2,
      node.position.dy - textPainter.height / 2,
    );
    textPainter.paint(canvas, textOffset);
  }

  void _drawExpandIcon(Canvas canvas, Paint paint, MindMapNode node) {
    paint.color = Colors.white;
    paint.style = PaintingStyle.fill;
    
    final iconSize = 16.0;
    final iconCenter = Offset(
      node.position.dx + node.width / 2 - iconSize / 2,
      node.position.dy - node.height / 2 + iconSize / 2,
    );
    
    canvas.drawCircle(iconCenter, iconSize / 2, paint);
    
    paint.color = Colors.grey[600]!;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    canvas.drawCircle(iconCenter, iconSize / 2, paint);
    
    paint.color = Colors.grey[700]!;
    paint.strokeWidth = 2;
    
    canvas.drawLine(
      Offset(iconCenter.dx - 4, iconCenter.dy),
      Offset(iconCenter.dx + 4, iconCenter.dy),
      paint,
    );
    
    if (!node.isExpanded) {
      canvas.drawLine(
        Offset(iconCenter.dx, iconCenter.dy - 4),
        Offset(iconCenter.dx, iconCenter.dy + 4),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
