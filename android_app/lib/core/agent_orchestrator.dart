/// NEXORA Agent permission-controlled tool execution model.
enum ToolPermission {
  alwaysAllowLocal,
  requireUserApproval,
  denied,
}

class AgentToolSpec {
  final String name;
  final String description;
  final ToolPermission permission;
  final bool requiresNetwork;

  const AgentToolSpec({
    required this.name,
    required this.description,
    required this.permission,
    this.requiresNetwork = false,
  });
}

class AgentOrchestrator {
  final List<AgentToolSpec> _tools = const [
    AgentToolSpec(
      name: 'memory.search',
      description: 'Search local offline NEXORA memory entries.',
      permission: ToolPermission.alwaysAllowLocal,
    ),
    AgentToolSpec(
      name: 'files.read',
      description: 'Read a user-selected document on device.',
      permission: ToolPermission.requireUserApproval,
    ),
  ];

  List<AgentToolSpec> get availableTools => _tools;

  bool canExecuteSilently(String toolName) {
    final tool = _tools.firstWhere(
      (t) => t.name == toolName,
      orElse: () => const AgentToolSpec(
        name: 'unknown',
        description: '',
        permission: ToolPermission.denied,
      ),
    );
    return tool.permission == ToolPermission.alwaysAllowLocal && !tool.requiresNetwork;
  }
}
