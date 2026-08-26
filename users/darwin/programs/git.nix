{ ... }:

{
  programs.git = {
    enable = true;

    attributes = [
      "* merge=mergiraf"
    ];

    settings = {
      # CHANGE ME
      user = {
        name = "your-name";
        email = "you@example.com";
      };

      tag.forceSignAnnotated = false;

      merge = {
        conflictStyle = "diff3";
        mergiraf = {
          name = "mergiraf";
          driver = "mergiraf merge --git %O %A %B -s %S -x %X -y %Y -p %P -l %L";
        };
      };

      diff = {
        external = "difft";
        tool = "difftastic";
      };

      difftool = {
        prompt = false;
        difftastic.cmd = ''difft "$MERGED" "$LOCAL" "abcdef1" "100644" "$REMOTE" "abcdef2" "100644"'';
      };

      pager.difftool = true;

      alias = {
        dlog = "-c diff.external=difft log --ext-diff";
        dshow = "-c diff.external=difft show --ext-diff";
        ddiff = "-c diff.external=difft diff";
        dl = "-c diff.external=difft log -p --ext-diff";
        ds = "-c diff.external=difft show --ext-diff";
        dft = "-c diff.external=difft diff";
      };
    };
  };
}
