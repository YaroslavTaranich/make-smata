export type ActionState = {
  status: "idle" | "success" | "error";
  message: string;
  nonce: number;
  href?: string;
};

export const initialActionState: ActionState = {
  status: "idle",
  message: "",
  nonce: 0,
};
