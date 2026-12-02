const vscode = require('vscode');

function activate(context) {
  context.subscriptions.push(
    vscode.commands.registerCommand('mdPreviewCommentStyle.openCss', () => {
      const css = vscode.Uri.joinPath(context.extensionUri, 'markdown-preview-comment.css');
      return vscode.window.showTextDocument(css);
    })
  );
}

function deactivate() {}

module.exports = { activate, deactivate };
