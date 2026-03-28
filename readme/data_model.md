::: warning
{} 表示对象（Object）
{
    键: 值
}
[] 表示数组（Array）
[
  "apple",
  "banana",
  "cherry"
]
:::

**正式版JSON结构**
{
  "id": "q_1001",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_03",
    "name": "应用层"
  },
  "type": "single_choice",
  "difficulty": 2,
  "stem": {
    "text": "HTTP 默认端口是哪个？"
  },
  "content": {},
  "answer": {},
  "explanation": {
    "text": "HTTP 默认端口通常是 80。"
  },
  "tags": ["HTTP", "应用层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}

*各题型JSON示例*
**单选题 single_choice**
{
  "id": "q_1001",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_03",
    "name": "应用层"
  },
  "type": "single_choice",
  "difficulty": 1,
  "stem": {
    "text": "HTTP 默认端口是哪个？"
  },
  "content": {
    "options": [
      { "key": "A", "text": "21" },
      { "key": "B", "text": "80" },
      { "key": "C", "text": "443" },
      { "key": "D", "text": "25" }
    ]
  },
  "answer": {
    "correct_keys": ["B"]
  },
  "explanation": {
    "text": "HTTP 默认端口通常是 80。"
  },
  "tags": ["HTTP", "应用层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**多选题 multiple_choice**
{
  "id": "q_1002",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_02",
    "name": "传输层"
  },
  "type": "multiple_choice",
  "difficulty": 2,
  "stem": {
    "text": "下面哪些属于传输层协议？"
  },
  "content": {
    "options": [
      { "key": "A", "text": "TCP" },
      { "key": "B", "text": "UDP" },
      { "key": "C", "text": "IP" },
      { "key": "D", "text": "ARP" }
    ]
  },
  "answer": {
    "correct_keys": ["A", "B"]
  },
  "explanation": {
    "text": "TCP 和 UDP 属于传输层协议。"
  },
  "tags": ["TCP", "UDP", "传输层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**判断题 true_false**
{
  "id": "q_1003",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_02",
    "name": "传输层"
  },
  "type": "true_false",
  "difficulty": 1,
  "stem": {
    "text": "UDP 是面向连接的协议。"
  },
  "content": {},
  "answer": {
    "correct": false
  },
  "explanation": {
    "text": "UDP 是无连接协议。"
  },
  "tags": ["UDP", "传输层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**填空题 fill_blank**
{
  "id": "q_1004",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_02",
    "name": "传输层"
  },
  "type": "fill_blank",
  "difficulty": 2,
  "stem": {
    "text": "TCP 是一种____连接的协议。"
  },
  "content": {
    "blank_count": 1
  },
  "answer": {
    "blanks": [
      {
        "index": 1,
        "accepted_answers": ["面向", "有"]
      }
    ]
  },
  "explanation": {
    "text": "TCP 是面向连接的协议。"
  },
  "tags": ["TCP", "传输层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**多空题**
{
  "id": "q_1005",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_02",
    "name": "传输层"
  },
  "type": "fill_blank",
  "difficulty": 2,
  "stem": {
    "text": "____ 是面向连接协议，____ 是无连接协议。"
  },
  "content": {
    "blank_count": 2
  },
  "answer": {
    "blanks": [
      {
        "index": 1,
        "accepted_answers": ["TCP"]
      },
      {
        "index": 2,
        "accepted_answers": ["UDP"]
      }
    ]
  },
  "explanation": {
    "text": "TCP 面向连接，UDP 无连接。"
  },
  "tags": ["TCP", "UDP", "传输层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**简答题 short_answer**
{
  "id": "q_1006",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_02",
    "name": "传输层"
  },
  "type": "short_answer",
  "difficulty": 3,
  "stem": {
    "text": "请简述 TCP 和 UDP 的主要区别。"
  },
  "content": {
    "max_length": 300
  },
  "answer": {
    "reference_answer": "TCP 面向连接、可靠传输；UDP 无连接、开销小、传输快。"
  },
  "explanation": {
    "text": "简答题一般用于人工评分或关键词匹配。"
  },
  "tags": ["TCP", "UDP", "传输层"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**关键词评分版**
{
  "answer": {
    "scoring_points": [
      "TCP 面向连接",
      "TCP 可靠传输",
      "UDP 无连接",
      "UDP 开销小"
    ]
  }
}
**排序题 ordering**
{
  "id": "q_1007",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_02",
    "name": "传输层"
  },
  "type": "ordering",
  "difficulty": 2,
  "stem": {
    "text": "请按 TCP 三次握手的正确顺序排列以下步骤。"
  },
  "content": {
    "items": [
      { "key": "A", "text": "客户端发送 SYN" },
      { "key": "B", "text": "服务端返回 SYN+ACK" },
      { "key": "C", "text": "客户端发送 ACK" }
    ]
  },
  "answer": {
    "correct_order": ["A", "B", "C"]
  },
  "explanation": {
    "text": "三次握手顺序是 SYN -> SYN+ACK -> ACK。"
  },
  "tags": ["TCP", "三次握手"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**匹配题 matching**
{
  "id": "q_1008",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_01",
    "name": "网络分层"
  },
  "type": "matching",
  "difficulty": 3,
  "stem": {
    "text": "请将协议与所属层对应起来。"
  },
  "content": {
    "left_items": [
      { "key": "L1", "text": "HTTP" },
      { "key": "L2", "text": "TCP" },
      { "key": "L3", "text": "IP" }
    ],
    "right_items": [
      { "key": "R1", "text": "应用层" },
      { "key": "R2", "text": "传输层" },
      { "key": "R3", "text": "网络层" }
    ]
  },
  "answer": {
    "pairs": [
      { "left": "L1", "right": "R1" },
      { "left": "L2", "right": "R2" },
      { "left": "L3", "right": "R3" }
    ]
  },
  "explanation": {
    "text": "HTTP 属于应用层，TCP 属于传输层，IP 属于网络层。"
  },
  "tags": ["网络分层", "协议"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**材料题/组合题 case_analysis**
{
  "id": "q_2001",
  "course": {
    "id": "c_01",
    "name": "计算机网络"
  },
  "chapter": {
    "id": "ch_01_04",
    "name": "网络性能与优化"
  },
  "type": "case_analysis",
  "difficulty": 4,
  "stem": {
    "text": "阅读下面关于网络拥塞的材料，并回答问题。"
  },
  "content": {
    "material": {
      "text": "某系统在高并发情况下出现大量丢包和延迟升高，监控显示出口链路利用率接近 100%。"
    },
    "sub_questions": [
      {
        "id": "q_2001_1",
        "type": "single_choice",
        "stem": {
          "text": "最可能导致该问题的原因是？"
        },
        "content": {
          "options": [
            { "key": "A", "text": "链路拥塞" },
            { "key": "B", "text": "DNS 污染" },
            { "key": "C", "text": "时钟漂移" },
            { "key": "D", "text": "ARP 欺骗" }
          ]
        },
        "answer": {
          "correct_keys": ["A"]
        }
      },
      {
        "id": "q_2001_2",
        "type": "short_answer",
        "stem": {
          "text": "请简要说明改进措施。"
        },
        "content": {},
        "answer": {
          "reference_answer": "可从流量控制、队列管理、链路扩容、拥塞避免等方面优化。"
        }
      }
    ]
  },
  "answer": {},
  "explanation": {
    "text": "材料题由公共材料和多个子题组成。"
  },
  "tags": ["网络拥塞", "性能优化"],
  "status": "active",
  "version": 1,
  "created_at": "2026-03-26T12:00:00Z",
  "updated_at": "2026-03-26T12:00:00Z"
}
**整份题库文件示例**
[
  {
    "id": "q_1001",
    "course": {
      "id": "c_01",
      "name": "计算机网络"
    },
    "chapter": {
      "id": "ch_01_03",
      "name": "应用层"
    },
    "type": "single_choice",
    "difficulty": 1,
    "stem": {
      "text": "HTTP 默认端口是哪个？"
    },
    "content": {
      "options": [
        { "key": "A", "text": "21" },
        { "key": "B", "text": "80" },
        { "key": "C", "text": "443" },
        { "key": "D", "text": "25" }
      ]
    },
    "answer": {
      "correct_keys": ["B"]
    },
    "explanation": {
      "text": "HTTP 默认端口通常是 80。"
    },
    "tags": ["HTTP", "应用层"],
    "status": "active",
    "version": 1,
    "created_at": "2026-03-26T12:00:00Z",
    "updated_at": "2026-03-26T12:00:00Z"
  },
  {
    "id": "q_1002",
    "course": {
      "id": "c_01",
      "name": "计算机网络"
    },
    "chapter": {
      "id": "ch_01_02",
      "name": "传输层"
    },
    "type": "true_false",
    "difficulty": 1,
    "stem": {
      "text": "UDP 是面向连接的协议。"
    },
    "content": {},
    "answer": {
      "correct": false
    },
    "explanation": {
      "text": "UDP 是无连接协议。"
    },
    "tags": ["UDP", "传输层"],
    "status": "active",
    "version": 1,
    "created_at": "2026-03-26T12:00:00Z",
    "updated_at": "2026-03-26T12:00:00Z"
  }
]
**最适合当前阶段的简化版**
[
  {
    "id": "q_1001",
    "course": "计算机网络",
    "chapter": "应用层",
    "type": "single_choice",
    "difficulty": 1,
    "stem": "HTTP 默认端口是哪个？",
    "content": {
      "options": [
        { "key": "A", "text": "21" },
        { "key": "B", "text": "80" },
        { "key": "C", "text": "443" },
        { "key": "D", "text": "25" }
      ]
    },
    "answer": {
      "correct_keys": ["B"]
    },
    "explanation": "HTTP 默认端口通常是 80。"
  },
  {
    "id": "q_1002",
    "course": "计算机网络",
    "chapter": "传输层",
    "type": "true_false",
    "difficulty": 1,
    "stem": "UDP 是面向连接的协议。",
    "content": {},
    "answer": {
      "correct": false
    },
    "explanation": "UDP 是无连接协议。"
  }
]
**题型枚举建议**
[
  "single_choice",
  "multiple_choice",
  "true_false",
  "fill_blank",
  "short_answer",
  "ordering",
  "matching",
  "case_analysis"
]
