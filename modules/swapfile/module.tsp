import "@typespec/json-schema";
using TypeSpec.JsonSchema;

@jsonSchema("/modules/swapfile-latest.json")
model SwapfileModuleLatest {
  ...SwapfileModuleV1;
}

@jsonSchema("/modules/swapfile-v1.json")
model SwapfileModuleV1 {
  type: "swapfile" | "swapfile@v1" | "swapfile@latest";

  size?: string;

  path?: string;
}
