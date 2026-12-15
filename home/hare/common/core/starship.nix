{...}: {
  programs.starship.enable = false;
  programs.starship.settings = {
    prompt = "$username@$hostname $directory";
  };
}
