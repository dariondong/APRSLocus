library;

const int kIcomLanAudioHalfSequenceSpace = 0x8000;

const int kIcomLanAudioMaxReorderPackets = 4;

const int kIcomLanAudioLargeRxPacketSamples = 171;

const int kIcomLanAudioSmallRxPacketSamples = 69;

const int kIcomLanAudioMaxConcealedPackets = 2;

int incrementIcomLanAudioSequence(int sequence) => (sequence + 1) & 0xffff;

int icomLanAudioSequenceDistance(int from, int to) => (to - from) & 0xffff;

int icomLanSamplesPerReceivePacket(int sequence) =>
    sequence & 1 == 0
        ? kIcomLanAudioLargeRxPacketSamples
        : kIcomLanAudioSmallRxPacketSamples;
