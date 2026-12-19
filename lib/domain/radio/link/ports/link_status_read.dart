abstract interface class LinkStatusRead {
  bool isUp(String src);

  bool get anyLinkUp;

  bool get rxActive;
}
