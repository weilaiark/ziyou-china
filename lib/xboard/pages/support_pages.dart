import 'package:flutter/material.dart';

import '../api/models.dart';
import '../core/session.dart';
import '../ui/common.dart';

final _api = XboardSession.instance.api;

// ================================================================ tickets

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  Key _key = UniqueKey();

  void _reload() => setState(() => _key = UniqueKey());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('工单'))),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        final created = await Navigator.of(
          context,
        ).push<bool>(MaterialPageRoute(builder: (_) => const NewTicketPage()));
        if (created == true) _reload();
      },
      backgroundColor: context.xb.primary,
      foregroundColor: context.xb.onPrimary,
      icon: const Icon(Icons.add),
      label: Text(tr('新建工单')),
    ),
    body: AsyncPage<List<Ticket>>(
      key: _key,
      load: _api.tickets,
      builder: (context, list, _) {
        if (list.isEmpty) return EmptyHint(tr('没有工单。遇到问题可以点右下角提交'));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final t = list[i];
            final x = context.xb;
            final c = t.isClosed ? x.textMuted : x.primary;
            return XbCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: XbIconTile(
                  t.isClosed ? Icons.task_alt_rounded : Icons.forum_outlined,
                  color: c,
                  size: 38,
                ),
                title: Text(
                  t.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: XbText.body(context)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  tr('优先级：{0} · {1}', [
                    ticketLevelName(t.level),
                    formatDate(t.updatedAt, withTime: true),
                  ]),
                  style: XbText.caption(context),
                ),
                trailing: XbStatusPill(t.statusText, color: c),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TicketDetailPage(id: t.id),
                    ),
                  );
                  _reload();
                },
              ),
            );
          },
        );
      },
    ),
  );
}

class NewTicketPage extends StatefulWidget {
  const NewTicketPage({super.key});

  @override
  State<NewTicketPage> createState() => _NewTicketPageState();
}

class _NewTicketPageState extends State<NewTicketPage> {
  final subject = TextEditingController();
  final message = TextEditingController();
  int level = 1;

  @override
  void dispose() {
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (subject.text.trim().isEmpty || message.text.trim().isEmpty) {
      return toast(context, tr('请填写主题和内容'));
    }
    final ok = await runBusy(context, () async {
      await _api.createTicket(subject.text.trim(), level, message.text.trim());
      return true;
    });
    if (ok == true && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('新建工单'))),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: subject,
          decoration: InputDecoration(
            labelText: tr('主题'),
            prefixIcon: const Icon(Icons.title_rounded),
          ),
        ),
        SectionTitle(tr('优先级')),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 0, label: Text(tr('低'))),
            ButtonSegment(value: 1, label: Text(tr('中'))),
            ButtonSegment(value: 2, label: Text(tr('高'))),
          ],
          selected: {level},
          onSelectionChanged: (s) => setState(() => level = s.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: message,
          minLines: 6,
          maxLines: 12,
          decoration: InputDecoration(
            labelText: tr('问题描述'),
            alignLabelWithHint: true,
            hintText: tr('请写清楚：使用的设备、节点名称、出现的问题'),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _submit, child: Text(tr('提交'))),
      ],
    ),
  );
}

class TicketDetailPage extends StatefulWidget {
  const TicketDetailPage({super.key, required this.id});
  final int id;

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  Ticket? ticket;
  String? error;
  final input = TextEditingController();
  bool sending = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await _api.ticket(widget.id);
      if (mounted) setState(() => ticket = t);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  Future<void> _send() async {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() => sending = true);
    try {
      await _api.replyTicket(widget.id, text);
      input.clear();
      await _load();
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  void _retry() {
    setState(() => error = null);
    _load();
  }

  Future<void> _close() async {
    if (!await confirm(
      context,
      tr('关闭工单'),
      tr('问题已经解决了吗？关闭后不能再回复。'),
      ok: tr('关闭'),
    )) {
      return;
    }
    if (!mounted) return;
    final ok = await runBusy(context, () async {
      await _api.closeTicket(widget.id);
      return true;
    });
    if (ok == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final t = ticket;
    return Scaffold(
      appBar: AppBar(
        title: Text(t?.subject ?? tr('工单')),
        actions: [
          if (t != null && !t.isClosed)
            TextButton(onPressed: _close, child: Text(tr('关闭工单'))),
        ],
      ),
      body: error != null
          ? XbError(message: error!, onRetry: _retry)
          : t == null
          ? const XbListSkeleton(rows: 3)
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (t.isClosed)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: XbPill(
                              tr('工单已关闭'),
                              icon: Icons.lock_outline_rounded,
                            ),
                          ),
                        ),
                      for (final m in t.messages) _Bubble(message: m),
                    ],
                  ),
                ),
                if (!t.isClosed)
                  Container(
                    decoration: BoxDecoration(
                      color: x.surface,
                      border: Border(top: BorderSide(color: x.border)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: input,
                                minLines: 1,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: tr('回复客服…'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              style: IconButton.styleFrom(
                                backgroundColor: x.primary,
                                foregroundColor: x.onPrimary,
                                minimumSize: const Size(46, 46),
                              ),
                              onPressed: sending ? null : _send,
                              icon: sending
                                  ? SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: x.onPrimary,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Chat bubble: mine on the right (brand gradient), support on the left
/// with a small agent avatar.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final TicketMessage message;

  @override
  Widget build(BuildContext context) {
    final x = context.xb;
    final m = message;
    final me = m.isMe;
    final r = Radius.circular(XbRadius.lg);
    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        gradient: me ? x.brandGradient : null,
        color: me ? null : x.surface,
        border: me ? null : Border.all(color: x.border),
        borderRadius: BorderRadius.only(
          topLeft: r,
          topRight: r,
          bottomLeft: me ? r : const Radius.circular(4),
          bottomRight: me ? const Radius.circular(4) : r,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            m.message,
            style: XbText.body(context)
                .copyWith(color: me ? x.onPrimary : x.text),
          ),
          const SizedBox(height: 4),
          Text(
            tr('{0} · {1}', [
              me ? tr('我') : tr('客服'),
              formatDate(m.createdAt, withTime: true),
            ]),
            style: TextStyle(
              fontSize: 11,
              color: me ? x.onPrimary.withValues(alpha: 0.75) : x.textMuted,
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!me) ...[
            XbIconTile(Icons.support_agent_rounded, size: 30),
            const SizedBox(width: 8),
          ],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}

// ============================================================== knowledge

class KnowledgePage extends StatefulWidget {
  const KnowledgePage({super.key});

  @override
  State<KnowledgePage> createState() => _KnowledgePageState();
}

class _KnowledgePageState extends State<KnowledgePage> {
  String keyword = '';
  Key _key = UniqueKey();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('使用教程 / 帮助'))),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            decoration: InputDecoration(
              hintText: tr('搜索文章'),
              prefixIcon: Icon(Icons.search),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (v) => setState(() {
              keyword = v.trim();
              _key = UniqueKey();
            }),
          ),
        ),
        Expanded(
          child: AsyncPage<Map<String, List<Article>>>(
            key: _key,
            load: () => _api.knowledge(keyword: keyword),
            builder: (context, groups, _) {
              if (groups.isEmpty) return EmptyHint(tr('暂无文章'));
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  for (final entry in groups.entries) ...[
                    SectionTitle(entry.key),
                    XbGroup([
                      for (final a in entry.value)
                        ListTile(
                          leading: XbIconTile(Icons.article_outlined, size: 36),
                          title: Text(a.title),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ArticlePage(id: a.id, title: a.title),
                            ),
                          ),
                        ),
                    ]),
                  ],
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}

class ArticlePage extends StatelessWidget {
  const ArticlePage({super.key, required this.id, required this.title});
  final int id;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: AsyncPage<Article>(
      load: () => _api.article(id),
      builder: (context, a, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          XbContent(
            maxWidth: 760,
            child: XbCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title, style: XbText.title(context)),
                  const SizedBox(height: 6),
                  XbPill(
                    tr('更新于 {0}', [formatDate(a.updatedAt)]),
                    icon: Icons.schedule_rounded,
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    plainText(a.body),
                    style: XbText.body(context).copyWith(height: 1.75),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
